enum UserRole { user, admin }

enum BookingStatus { pending, paid, cancelled, expired, rescheduling }

enum PaymentStatus {
  pending,
  settlement,
  capture,
  deny,
  cancel,
  expire,
  failure
}

enum SeatClass { economy, business }

enum IdType { ktp, paspor }

enum RescheduleStatus { pending, completed, failed }

enum SortOption { priceAsc, priceDesc, departureAsc, durationAsc }

enum TimeFilter { pagi, siang, malam }

extension SeatClassLabel on SeatClass {
  String get label => this == SeatClass.economy ? 'Ekonomi' : 'Bisnis';
  String get value => name;
}

extension BookingStatusLabel on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Menunggu Pembayaran';
      case BookingStatus.paid:
        return 'Lunas';
      case BookingStatus.cancelled:
        return 'Dibatalkan';
      case BookingStatus.expired:
        return 'Kedaluwarsa';
      case BookingStatus.rescheduling:
        return 'Reschedule';
    }
  }
}

class Airport {
  const Airport(
      {required this.id,
      required this.code,
      required this.name,
      required this.city,
      this.country = 'Indonesia'});
  final String id;
  final String code;
  final String name;
  final String city;
  final String country;
}

class Airline {
  const Airline(
      {required this.id, required this.code, required this.name, this.logoUrl});
  final String id;
  final String code;
  final String name;
  final String? logoUrl;
}

class AircraftType {
  const AircraftType(
      {required this.id,
      required this.name,
      required this.columns,
      required this.rows});
  final String id;
  final String name;
  final List<String?> columns;
  final List<SeatLayoutRow> rows;
}

class SeatLayoutRow {
  const SeatLayoutRow(
      {required this.number,
      required this.seatClass,
      this.skip = const [],
      this.extraLegroom = false});
  final int number;
  final SeatClass seatClass;
  final List<String> skip;
  final bool extraLegroom;
}

class FlightSeat {
  const FlightSeat({
    required this.id,
    required this.flightId,
    required this.seatLabel,
    required this.seatClass,
    required this.seatType,
    required this.rowNumber,
    required this.columnLabel,
    required this.priceModifier,
    required this.isAvailable,
    this.passengerId,
  });
  final String id;
  final String flightId;
  final String seatLabel;
  final SeatClass seatClass;
  final String seatType;
  final int rowNumber;
  final String columnLabel;
  final int priceModifier;
  final bool isAvailable;
  final String? passengerId;
}

class Flight {
  const Flight({
    required this.id,
    required this.airline,
    required this.aircraftType,
    required this.flightNumber,
    required this.departureAirport,
    required this.arrivalAirport,
    required this.departureTime,
    required this.arrivalTime,
    required this.durationMinutes,
    required this.price,
    required this.seatClass,
    required this.availableSeats,
  });
  final String id;
  final Airline airline;
  final AircraftType? aircraftType;
  final String flightNumber;
  final Airport departureAirport;
  final Airport arrivalAirport;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final int durationMinutes;
  final int price;
  final SeatClass seatClass;
  final int availableSeats;
}

class Profile {
  const Profile(
      {required this.id,
      required this.fullName,
      required this.email,
      required this.role,
      this.avatarUrl,
      this.phone});
  final String id;
  final String fullName;
  final String email;
  final String? avatarUrl;
  final String? phone;
  final UserRole role;

  Profile copyWith(
          {String? fullName,
          String? email,
          String? avatarUrl,
          String? phone,
          UserRole? role}) =>
      Profile(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        phone: phone ?? this.phone,
        role: role ?? this.role,
      );
}

class PassengerInput {
  const PassengerInput(
      {required this.fullName,
      required this.idType,
      required this.idNumber,
      this.seatNumber});
  final String fullName;
  final IdType idType;
  final String idNumber;
  final String? seatNumber;
}

class Passenger {
  const Passenger(
      {required this.id,
      required this.fullName,
      required this.idType,
      this.idNumber,
      this.seatNumber});
  final String id;
  final String fullName;
  final IdType idType;
  final String? idNumber;
  final String? seatNumber;
}

class Payment {
  const Payment(
      {required this.id,
      required this.bookingId,
      required this.orderId,
      required this.grossAmount,
      required this.status,
      this.snapToken,
      this.snapRedirectUrl,
      this.paidAt});
  final String id;
  final String bookingId;
  final String orderId;
  final int grossAmount;
  final PaymentStatus status;
  final String? snapToken;
  final String? snapRedirectUrl;
  final DateTime? paidAt;
}

class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.flight,
    required this.bookingCode,
    required this.status,
    required this.totalPrice,
    required this.passengerCount,
    required this.passengers,
    required this.createdAt,
    this.contactEmail,
    this.contactPhone,
    this.payment,
    this.expiresAt,
    this.rescheduleCount = 0,
    this.creditBalance = 0,
  });
  final String id;
  final String userId;
  final Flight flight;
  final String bookingCode;
  final BookingStatus status;
  final int totalPrice;
  final int passengerCount;
  final List<Passenger> passengers;
  final String? contactEmail;
  final String? contactPhone;
  final Payment? payment;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final int rescheduleCount;
  final int creditBalance;

  Booking copyWith(
          {BookingStatus? status,
          Payment? payment,
          int? rescheduleCount,
          int? creditBalance,
          Flight? flight}) =>
      Booking(
        id: id,
        userId: userId,
        flight: flight ?? this.flight,
        bookingCode: bookingCode,
        status: status ?? this.status,
        totalPrice: totalPrice,
        passengerCount: passengerCount,
        passengers: passengers,
        contactEmail: contactEmail,
        contactPhone: contactPhone,
        payment: payment ?? this.payment,
        createdAt: createdAt,
        expiresAt: expiresAt,
        rescheduleCount: rescheduleCount ?? this.rescheduleCount,
        creditBalance: creditBalance ?? this.creditBalance,
      );
}

class RescheduleQuote {
  const RescheduleQuote(
      {required this.newFlight,
      required this.priceDifference,
      required this.rescheduleFee,
      required this.amountDue,
      required this.credit});
  final Flight newFlight;
  final int priceDifference;
  final int rescheduleFee;
  final int amountDue;
  final int credit;
}

class SearchQuery {
  const SearchQuery(
      {this.from,
      this.to,
      required this.departureDate,
      this.searchByMonth = false,
      this.passengers = 1,
      this.seatClass = SeatClass.economy});
  final String? from;
  final String? to;
  final DateTime departureDate;
  final bool searchByMonth;
  final int passengers;
  final SeatClass seatClass;

  SearchQuery copyWith(
          {String? from,
          String? to,
          DateTime? departureDate,
          bool? searchByMonth,
          int? passengers,
          SeatClass? seatClass}) =>
      SearchQuery(
        from: from ?? this.from,
        to: to ?? this.to,
        departureDate: departureDate ?? this.departureDate,
        searchByMonth: searchByMonth ?? this.searchByMonth,
        passengers: passengers ?? this.passengers,
        seatClass: seatClass ?? this.seatClass,
      );
}
