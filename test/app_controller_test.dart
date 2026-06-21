import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skytravelapp/core/models.dart';
import 'package:skytravelapp/core/providers.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  test('searchFlights sorts by cheapest price', () {
    final controller = container.read(appStateProvider.notifier);

    final flights = controller.searchFlights(sort: SortOption.priceAsc);

    expect(flights.map((flight) => flight.id), ['flt-2', 'flt-1']);
  });

  test('searchFlights filters by airline', () {
    final controller = container.read(appStateProvider.notifier);

    final flights = controller.searchFlights(airlineIds: {'qg'});

    expect(flights, hasLength(1));
    expect(flights.single.id, 'flt-2');
    expect(flights.single.airline.name, 'Citilink');
  });

  test('searchFlights filters by departure time', () {
    final controller = container.read(appStateProvider.notifier);

    final morningFlights = controller.searchFlights(
      timeFilters: {TimeFilter.pagi},
    );
    final afternoonFlights = controller.searchFlights(
      timeFilters: {TimeFilter.siang},
    );

    expect(morningFlights.map((flight) => flight.id), ['flt-1']);
    expect(afternoonFlights.map((flight) => flight.id), ['flt-2']);
  });

  test('searchFlights filters by max price', () {
    final controller = container.read(appStateProvider.notifier);

    final flights = controller.searchFlights(maxPrice: 1000000);

    expect(flights.map((flight) => flight.id), ['flt-2']);
  });

  test('quoteReschedule calculates credit when replacement is cheaper', () {
    final controller = container.read(appStateProvider.notifier);
    final booking = controller.bookingById('booking-demo-paid')!;
    final cheaperFlight = controller.flightById('flt-2')!;

    final quote = controller.quoteReschedule(booking, cheaperFlight);

    expect(quote.priceDifference, -270000);
    expect(quote.rescheduleFee, 50000);
    expect(quote.amountDue, 0);
    expect(quote.credit, 220000);
  });

  test('createBooking inserts pending booking with payment and passenger seat',
      () {
    final controller = container.read(appStateProvider.notifier);
    controller.loginUser();
    final flight = controller.flightById('flt-1')!;

    final booking = controller.createBooking(
      flight: flight,
      passengers: const [
        PassengerInput(
          fullName: 'Budi Santoso',
          idType: IdType.ktp,
          idNumber: '3174090101010001',
          seatNumber: '10A',
        ),
      ],
      contactEmail: 'budi@example.com',
      contactPhone: '081234567890',
    );

    final stateBooking = container.read(appStateProvider).bookings.first;

    expect(stateBooking.id, booking.id);
    expect(stateBooking.status, BookingStatus.pending);
    expect(stateBooking.passengerCount, 1);
    expect(stateBooking.contactEmail, 'budi@example.com');
    expect(stateBooking.contactPhone, '081234567890');
    expect(stateBooking.passengers.single.fullName, 'Budi Santoso');
    expect(stateBooking.passengers.single.idType, IdType.ktp);
    expect(stateBooking.passengers.single.seatNumber, '10A');
    expect(stateBooking.totalPrice, 1325000);
    expect(stateBooking.payment?.status, PaymentStatus.pending);
    expect(stateBooking.payment?.grossAmount, stateBooking.totalPrice);
    expect(stateBooking.expiresAt, isNotNull);
  });

  test('expireOverdueBookings expires pending bookings after deadline', () {
    final controller = container.read(appStateProvider.notifier);
    controller.loginUser();
    final flight = controller.flightById('flt-1')!;
    final booking = controller.createBooking(
      flight: flight,
      passengers: const [
        PassengerInput(
          fullName: 'Budi Santoso',
          idType: IdType.ktp,
          idNumber: '3174090101010001',
        ),
      ],
      contactEmail: 'budi@example.com',
      contactPhone: '081234567890',
    );

    final expiredCount = controller.expireOverdueBookings(
      now: booking.expiresAt!.add(const Duration(seconds: 1)),
    );
    final expiredBooking = controller.bookingById(booking.id)!;

    expect(expiredCount, 1);
    expect(expiredBooking.status, BookingStatus.expired);
    expect(expiredBooking.payment?.status, PaymentStatus.expire);
  });

  test('expireOverdueBookings ignores paid bookings after deadline', () {
    final controller = container.read(appStateProvider.notifier);
    controller.loginUser();
    final flight = controller.flightById('flt-1')!;
    final booking = controller.createBooking(
      flight: flight,
      passengers: const [
        PassengerInput(
          fullName: 'Budi Santoso',
          idType: IdType.ktp,
          idNumber: '3174090101010001',
        ),
      ],
      contactEmail: 'budi@example.com',
      contactPhone: '081234567890',
    );
    controller.markBookingPaid(booking.id);

    final expiredCount = controller.expireOverdueBookings(
      now: booking.expiresAt!.add(const Duration(seconds: 1)),
    );
    final paidBooking = controller.bookingById(booking.id)!;

    expect(expiredCount, 0);
    expect(paidBooking.status, BookingStatus.paid);
    expect(paidBooking.payment?.status, PaymentStatus.settlement);
  });
}
