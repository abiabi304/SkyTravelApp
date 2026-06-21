import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'constants/app_constants.dart';
import 'models.dart';

final appStateProvider = StateNotifierProvider<AppController, AppState>(
  AppController.new,
);

class AppState {
  const AppState({
    required this.airports,
    required this.airlines,
    required this.aircraftTypes,
    required this.flights,
    required this.seats,
    required this.bookings,
    required this.profile,
    required this.search,
  });

  final List<Airport> airports;
  final List<Airline> airlines;
  final List<AircraftType> aircraftTypes;
  final List<Flight> flights;
  final Map<String, List<FlightSeat>> seats;
  final List<Booking> bookings;
  final Profile? profile;
  final SearchQuery search;

  bool get isLoggedIn => profile != null;
  AppState copyWith({
    List<Airport>? airports,
    List<Airline>? airlines,
    List<AircraftType>? aircraftTypes,
    List<Flight>? flights,
    Map<String, List<FlightSeat>>? seats,
    List<Booking>? bookings,
    Profile? profile,
    bool clearProfile = false,
    SearchQuery? search,
  }) {
    return AppState(
      airports: airports ?? this.airports,
      airlines: airlines ?? this.airlines,
      aircraftTypes: aircraftTypes ?? this.aircraftTypes,
      flights: flights ?? this.flights,
      seats: seats ?? this.seats,
      bookings: bookings ?? this.bookings,
      profile: clearProfile ? null : profile ?? this.profile,
      search: search ?? this.search,
    );
  }
}

class AppController extends StateNotifier<AppState> {
  AppController(this.ref) : super(_MockData.initial());
  final Ref ref;

  void loginUser({String email = 'user@skytravel.test'}) {
    state = state.copyWith(
      profile: Profile(
        id: 'user-1',
        fullName: 'Budi Santoso',
        email: email,
        role: UserRole.user,
        phone: '081234567890',
      ),
    );
  }

  void logout() => state = state.copyWith(clearProfile: true);

  void updateProfile(Profile profile) =>
      state = state.copyWith(profile: profile);

  void updateSearch(SearchQuery search) =>
      state = state.copyWith(search: search);

  List<Flight> searchFlights({
    SearchQuery? query,
    SortOption sort = SortOption.departureAsc,
    Set<String> airlineIds = const {},
    Set<TimeFilter> timeFilters = const {},
    int? maxPrice,
  }) {
    final q = query ?? state.search;
    Iterable<Flight> result = state.flights.where((flight) {
      final fromOk = q.from == null || flight.departureAirport.id == q.from;
      final toOk = q.to == null || flight.arrivalAirport.id == q.to;
      final classOk = flight.seatClass == q.seatClass;
      final dateOk = q.searchByMonth
          ? flight.departureTime.year == q.departureDate.year &&
              flight.departureTime.month == q.departureDate.month
          : _sameDay(flight.departureTime, q.departureDate);
      final airlineOk =
          airlineIds.isEmpty || airlineIds.contains(flight.airline.id);
      final timeOk = timeFilters.isEmpty ||
          timeFilters
              .any((filter) => _matchesTime(filter, flight.departureTime));
      final priceOk = maxPrice == null || flight.price <= maxPrice;
      return fromOk &&
          toOk &&
          classOk &&
          dateOk &&
          airlineOk &&
          timeOk &&
          priceOk &&
          flight.availableSeats >= q.passengers;
    });

    final list = result.toList();
    switch (sort) {
      case SortOption.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.departureAsc:
        list.sort((a, b) => a.departureTime.compareTo(b.departureTime));
      case SortOption.durationAsc:
        list.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
    }
    return list;
  }

  Flight? flightById(String id) {
    for (final flight in state.flights) {
      if (flight.id == id) return flight;
    }
    return null;
  }

  Booking? bookingById(String id) {
    for (final booking in state.bookings) {
      if (booking.id == id) return booking;
    }
    return null;
  }

  List<FlightSeat> seatsForFlight(String flightId) =>
      state.seats[flightId] ?? const [];

  Booking createBooking({
    required Flight flight,
    required List<PassengerInput> passengers,
    required String contactEmail,
    required String contactPhone,
  }) {
    final now = DateTime.now();
    final totalPrice = passengers.fold<int>(
      0,
      (total, passenger) =>
          total + flight.price + _seatModifier(flight.id, passenger.seatNumber),
    );
    final booking = Booking(
      id: 'booking-${now.millisecondsSinceEpoch}',
      userId: state.profile?.id ?? 'user-1',
      flight: flight,
      bookingCode: 'SKY${now.millisecondsSinceEpoch.toString().substring(7)}',
      status: BookingStatus.pending,
      totalPrice: totalPrice,
      passengerCount: passengers.length,
      contactEmail: contactEmail,
      contactPhone: contactPhone,
      passengers: [
        for (var i = 0; i < passengers.length; i++)
          Passenger(
            id: 'passenger-${now.millisecondsSinceEpoch}-$i',
            fullName: passengers[i].fullName,
            idType: passengers[i].idType,
            idNumber: passengers[i].idNumber,
            seatNumber: passengers[i].seatNumber,
          ),
      ],
      payment: Payment(
        id: 'payment-${now.millisecondsSinceEpoch}',
        bookingId: 'booking-${now.millisecondsSinceEpoch}',
        orderId: 'ORDER-${now.millisecondsSinceEpoch}',
        grossAmount: totalPrice,
        status: PaymentStatus.pending,
        snapToken: 'mock-snap-token',
        snapRedirectUrl: 'https://app.sandbox.midtrans.com/snap/v2/vtweb/mock',
      ),
      createdAt: now,
      expiresAt:
          now.add(const Duration(minutes: AppConstants.bookingExpiryMinutes)),
    );
    state = state.copyWith(bookings: [booking, ...state.bookings]);
    return booking;
  }

  void markBookingPaid(String bookingId) =>
      _updateBooking(bookingId, (booking) {
        final payment = booking.payment;
        return booking.copyWith(
          status: BookingStatus.paid,
          payment: payment == null
              ? null
              : Payment(
                  id: payment.id,
                  bookingId: payment.bookingId,
                  orderId: payment.orderId,
                  grossAmount: payment.grossAmount,
                  status: PaymentStatus.settlement,
                  snapToken: payment.snapToken,
                  snapRedirectUrl: payment.snapRedirectUrl,
                  paidAt: DateTime.now(),
                ),
        );
      });

  void cancelBooking(String bookingId) => _updateBooking(bookingId,
      (booking) => booking.copyWith(status: BookingStatus.cancelled));

  void expireBooking(String bookingId) =>
      _updateBooking(bookingId, _expiredBooking);

  int expireOverdueBookings({DateTime? now}) {
    final reference = now ?? DateTime.now();
    var expiredCount = 0;
    final updatedBookings = <Booking>[];

    for (final booking in state.bookings) {
      final isOverdue = booking.status == BookingStatus.pending &&
          booking.expiresAt != null &&
          !booking.expiresAt!.isAfter(reference);
      if (isOverdue) {
        updatedBookings.add(_expiredBooking(booking));
        expiredCount++;
      } else {
        updatedBookings.add(booking);
      }
    }

    if (expiredCount > 0) {
      state = state.copyWith(bookings: updatedBookings);
    }
    return expiredCount;
  }

  RescheduleQuote quoteReschedule(Booking booking, Flight newFlight) {
    final priceDifference =
        (newFlight.price - booking.flight.price) * booking.passengerCount;
    final totalDelta =
        priceDifference + AppConstants.rescheduleFee - booking.creditBalance;
    return RescheduleQuote(
      newFlight: newFlight,
      priceDifference: priceDifference,
      rescheduleFee: AppConstants.rescheduleFee,
      amountDue: totalDelta > 0 ? totalDelta : 0,
      credit: totalDelta < 0 ? totalDelta.abs() : 0,
    );
  }

  void completeReschedule(Booking booking, Flight newFlight) {
    final quote = quoteReschedule(booking, newFlight);
    _updateBooking(
      booking.id,
      (b) => b.copyWith(
        flight: newFlight,
        rescheduleCount: b.rescheduleCount + 1,
        creditBalance: quote.credit,
        status: BookingStatus.paid,
      ),
    );
  }

  void upsertAirport(Airport airport) {
    final others =
        state.airports.where((item) => item.id != airport.id).toList();
    state = state.copyWith(
        airports: [...others, airport]
          ..sort((a, b) => a.code.compareTo(b.code)));
  }

  void upsertAirline(Airline airline) {
    final others =
        state.airlines.where((item) => item.id != airline.id).toList();
    state = state.copyWith(
        airlines: [...others, airline]
          ..sort((a, b) => a.code.compareTo(b.code)));
  }

  void upsertFlight(Flight flight) {
    final others = state.flights.where((item) => item.id != flight.id).toList();
    state = state.copyWith(
        flights: [...others, flight]
          ..sort((a, b) => a.departureTime.compareTo(b.departureTime)));
  }

  void _updateBooking(
      String bookingId, Booking Function(Booking booking) update) {
    state = state.copyWith(
      bookings: [
        for (final booking in state.bookings)
          if (booking.id == bookingId) update(booking) else booking
      ],
    );
  }

  Booking _expiredBooking(Booking booking) {
    final payment = booking.payment;
    return booking.copyWith(
      status: BookingStatus.expired,
      payment: payment == null
          ? null
          : Payment(
              id: payment.id,
              bookingId: payment.bookingId,
              orderId: payment.orderId,
              grossAmount: payment.grossAmount,
              status: PaymentStatus.expire,
              snapToken: payment.snapToken,
              snapRedirectUrl: payment.snapRedirectUrl,
              paidAt: payment.paidAt,
            ),
    );
  }

  int _seatModifier(String flightId, String? seatNumber) {
    if (seatNumber == null) return 0;
    for (final seat in seatsForFlight(flightId)) {
      if (seat.seatLabel == seatNumber) return seat.priceModifier;
    }
    return 0;
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool _matchesTime(TimeFilter filter, DateTime departureTime) {
    final hour = departureTime.hour;
    switch (filter) {
      case TimeFilter.pagi:
        return hour >= 5 && hour < 12;
      case TimeFilter.siang:
        return hour >= 12 && hour < 18;
      case TimeFilter.malam:
        return hour >= 18 || hour < 5;
    }
  }
}

class _MockData {
  static AppState initial() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    const airports = [
      Airport(
          id: 'cgk',
          code: 'CGK',
          name: 'Soekarno-Hatta International Airport',
          city: 'Jakarta'),
      Airport(
          id: 'dps',
          code: 'DPS',
          name: 'I Gusti Ngurah Rai International Airport',
          city: 'Denpasar'),
      Airport(
          id: 'sub',
          code: 'SUB',
          name: 'Juanda International Airport',
          city: 'Surabaya'),
      Airport(
          id: 'upg',
          code: 'UPG',
          name: 'Sultan Hasanuddin International Airport',
          city: 'Makassar'),
      Airport(
          id: 'kno',
          code: 'KNO',
          name: 'Kualanamu International Airport',
          city: 'Medan'),
    ];
    const airlines = [
      Airline(id: 'ga', code: 'GA', name: 'Garuda Indonesia'),
      Airline(id: 'jt', code: 'JT', name: 'Lion Air'),
      Airline(id: 'qg', code: 'QG', name: 'Citilink'),
      Airline(id: 'id', code: 'ID', name: 'Batik Air'),
      Airline(id: 'qz', code: 'QZ', name: 'AirAsia Indonesia'),
    ];
    const aircraft = AircraftType(
      id: 'a320',
      name: 'Airbus A320',
      columns: ['A', 'B', 'C', null, 'D', 'E', 'F'],
      rows: [
        SeatLayoutRow(
            number: 1, seatClass: SeatClass.business, extraLegroom: true),
        SeatLayoutRow(number: 2, seatClass: SeatClass.business),
        SeatLayoutRow(
            number: 10, seatClass: SeatClass.economy, extraLegroom: true),
        SeatLayoutRow(number: 11, seatClass: SeatClass.economy),
        SeatLayoutRow(number: 12, seatClass: SeatClass.economy),
        SeatLayoutRow(number: 13, seatClass: SeatClass.economy),
      ],
    );

    Flight makeFlight(String id, Airline airline, Airport from, Airport to,
        int dayOffset, int hour, int minutes, int price, SeatClass seatClass) {
      final departure =
          today.add(Duration(days: dayOffset, hours: hour, minutes: minutes));
      final duration = from.id == 'cgk' && to.id == 'dps' ? 115 : 95;
      return Flight(
        id: id,
        airline: airline,
        aircraftType: aircraft,
        flightNumber: '${airline.code}-${400 + id.hashCode.abs() % 500}',
        departureAirport: from,
        arrivalAirport: to,
        departureTime: departure,
        arrivalTime: departure.add(Duration(minutes: duration)),
        durationMinutes: duration,
        price: price,
        seatClass: seatClass,
        availableSeats: 18 + id.hashCode.abs() % 50,
      );
    }

    final flights = [
      makeFlight('flt-1', airlines[0], airports[0], airports[1], 1, 8, 15,
          1250000, SeatClass.economy),
      makeFlight('flt-2', airlines[2], airports[0], airports[1], 1, 13, 0,
          980000, SeatClass.economy),
      makeFlight('flt-3', airlines[3], airports[0], airports[1], 1, 19, 30,
          1650000, SeatClass.business),
      makeFlight('flt-4', airlines[1], airports[1], airports[0], 2, 10, 45,
          1025000, SeatClass.economy),
      makeFlight('flt-5', airlines[0], airports[0], airports[2], 3, 9, 10,
          850000, SeatClass.economy),
      makeFlight('flt-6', airlines[4], airports[2], airports[1], 6, 16, 20,
          1100000, SeatClass.economy),
      makeFlight('flt-7', airlines[3], airports[0], airports[3], 12, 7, 40,
          1350000, SeatClass.economy),
      makeFlight('flt-8', airlines[0], airports[4], airports[0], 20, 12, 25,
          1450000, SeatClass.business),
    ];

    final seats = <String, List<FlightSeat>>{
      for (final flight in flights)
        flight.id: [
          for (final row in aircraft.rows)
            for (final column in aircraft.columns)
              if (column != null)
                FlightSeat(
                  id: '${flight.id}-${row.number}$column',
                  flightId: flight.id,
                  seatLabel: '${row.number}$column',
                  seatClass: row.seatClass,
                  seatType: column == 'A' || column == 'F'
                      ? 'window'
                      : column == 'C' || column == 'D'
                          ? 'aisle'
                          : 'middle',
                  rowNumber: row.number,
                  columnLabel: column,
                  priceModifier: row.extraLegroom ? 75000 : 0,
                  isAvailable: !('${row.number}$column'.contains('B') &&
                      flight.id == 'flt-1'),
                ),
        ],
    };

    final paidBooking = Booking(
      id: 'booking-demo-paid',
      userId: 'user-1',
      flight: flights[0],
      bookingCode: 'SKY240601',
      status: BookingStatus.paid,
      totalPrice: flights[0].price,
      passengerCount: 1,
      contactEmail: 'user@skytravel.test',
      contactPhone: '081234567890',
      passengers: const [
        Passenger(
            id: 'pax-1',
            fullName: 'Budi Santoso',
            idType: IdType.ktp,
            idNumber: '3174090101010001',
            seatNumber: '10A')
      ],
      payment: Payment(
          id: 'pay-1',
          bookingId: 'booking-demo-paid',
          orderId: 'ORDER-SKY240601',
          grossAmount: flights[0].price,
          status: PaymentStatus.settlement,
          paidAt: now),
      createdAt: now.subtract(const Duration(days: 1)),
      rescheduleCount: 0,
    );

    return AppState(
      airports: airports,
      airlines: airlines,
      aircraftTypes: const [aircraft],
      flights: flights,
      seats: seats,
      bookings: [paidBooking],
      profile: null,
      search: SearchQuery(
        from: 'cgk',
        to: 'dps',
        departureDate: today.add(const Duration(days: 1)),
      ),
    );
  }
}
