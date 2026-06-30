import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models.dart';
import 'dio_client.dart';

final remoteApiProvider = Provider<RemoteApi>((ref) {
  return RemoteApi(ref.watch(dioProvider));
});

class HomeBootstrapResult {
  const HomeBootstrapResult({
    required this.airports,
    required this.airlines,
    required this.popularFlights,
  });

  final List<Airport> airports;
  final List<Airline> airlines;
  final List<Flight> popularFlights;
}

class FlightSearchResult {
  const FlightSearchResult({
    required this.items,
    required this.total,
    required this.hasMore,
  });

  final List<Flight> items;
  final int total;
  final bool hasMore;
}

class BookingListResult {
  const BookingListResult({
    required this.items,
    required this.total,
    required this.hasMore,
  });

  final List<Booking> items;
  final int total;
  final bool hasMore;
}

class SeatMapResult {
  const SeatMapResult({required this.layout, required this.seats});

  final AircraftType? layout;
  final List<FlightSeat> seats;
}

class PaymentInitResult {
  const PaymentInitResult({
    required this.snapToken,
    required this.redirectUrl,
    required this.orderId,
  });

  final String snapToken;
  final String redirectUrl;
  final String orderId;
}

class RescheduleInitResult {
  const RescheduleInitResult({
    required this.rescheduleId,
    required this.amountDue,
    required this.requiresPayment,
    required this.newTotal,
    required this.priceDifference,
    required this.rescheduleFee,
  });

  final String rescheduleId;
  final int amountDue;
  final bool requiresPayment;
  final int newTotal;
  final int priceDifference;
  final int rescheduleFee;
}

class ReschedulePaymentResult {
  const ReschedulePaymentResult({
    required this.requiresPayment,
    this.snapToken,
    this.redirectUrl,
    this.orderId,
  });

  final bool requiresPayment;
  final String? snapToken;
  final String? redirectUrl;
  final String? orderId;
}

class RemoteApi {
  const RemoteApi(this._dio);

  final Dio _dio;

  Future<Profile> fetchMe() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/mobile/me');
    final data = response.data ?? const <String, dynamic>{};
    return _parseProfile(_asMap(data['profile']));
  }

  Future<HomeBootstrapResult> fetchHomeBootstrap() async {
    final response =
        await _dio.get<Map<String, dynamic>>('/api/mobile/home/bootstrap');
    final data = response.data ?? const <String, dynamic>{};
    return HomeBootstrapResult(
      airports: _asList(data['airports']).map(_parseAirport).toList(),
      airlines: _asList(data['airlines']).map(_parseAirline).toList(),
      popularFlights:
          _asList(data['popularFlights']).map(_parseFlight).toList(),
    );
  }

  Future<FlightSearchResult> searchFlights({
    required SearchQuery query,
    SortOption sort = SortOption.departureAsc,
    Set<String> airlineIds = const {},
    Set<TimeFilter> timeFilters = const {},
    int? maxPrice,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/mobile/flights/search',
      queryParameters: {
        if (query.from != null) 'from': query.from,
        if (query.to != null) 'to': query.to,
        if (query.searchByMonth)
          'month': _monthParam(query.departureDate)
        else
          'date': _dateParam(query.departureDate),
        'searchByMonth': query.searchByMonth.toString(),
        'passengers': query.passengers,
        'seatClass': query.seatClass.name,
        if (airlineIds.isNotEmpty) 'airlineIds': airlineIds.join(','),
        if (timeFilters.isNotEmpty)
          'timeFilters': timeFilters.map((item) => item.name).join(','),
        if (maxPrice != null) 'maxPrice': maxPrice,
        'sort': _sortParam(sort),
        'page': 1,
        'limit': 20,
      },
    );
    final data = response.data ?? const <String, dynamic>{};
    final meta = _asMap(data['meta']);
    return FlightSearchResult(
      items: _asList(data['items']).map(_parseFlight).toList(),
      total: _asInt(meta['total']),
      hasMore: meta['hasMore'] == true,
    );
  }

  Future<BookingListResult> fetchBookings({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/mobile/bookings',
      queryParameters: {'page': page, 'limit': limit},
    );
    final data = response.data ?? const <String, dynamic>{};
    final meta = _asMap(data['meta']);
    return BookingListResult(
      items: _asList(data['items']).map(_parseBooking).toList(),
      total: _asInt(meta['total']),
      hasMore: meta['hasMore'] == true,
    );
  }

  Future<Booking> fetchBookingDetail(String bookingId) async {
    final response =
        await _dio.get<Map<String, dynamic>>('/api/mobile/bookings/$bookingId');
    final data = response.data ?? const <String, dynamic>{};
    return _parseBooking(_asMap(data['booking']));
  }

  Future<SeatMapResult> fetchSeats(String flightId) async {
    final response =
        await _dio.get<Map<String, dynamic>>('/api/flights/$flightId/seats');
    final data = response.data ?? const <String, dynamic>{};
    return SeatMapResult(
      layout: _parseSeatLayout(flightId, _asMap(data['layout'])),
      seats: _asList(data['seats']).map(_parseFlightSeat).toList(),
    );
  }

  Future<String> createBooking({
    required String flightId,
    required List<PassengerInput> passengers,
    required String contactEmail,
    required String contactPhone,
  }) async {
    final seatAssignments = <String, String>{};
    for (var i = 0; i < passengers.length; i++) {
      final seatNumber = passengers[i].seatNumber;
      if (seatNumber != null && seatNumber.isNotEmpty) {
        seatAssignments['$i'] = seatNumber;
      }
    }

    final response = await _dio.post<Map<String, dynamic>>(
      '/api/bookings/create',
      data: {
        'flightId': flightId,
        'passengers': [
          for (final passenger in passengers)
            {
              'full_name': passenger.fullName,
              'id_type': passenger.idType.name,
              'id_number': passenger.idNumber,
            },
        ],
        'contactEmail': contactEmail,
        'contactPhone': contactPhone,
        if (seatAssignments.isNotEmpty) 'seatAssignments': seatAssignments,
      },
    );
    final data = response.data ?? const <String, dynamic>{};
    return _asString(data['bookingId']);
  }

  Future<PaymentInitResult> createPaymentTransaction(
    String bookingId, {
    String? finishUrl,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/midtrans/create-transaction',
      data: {
        'bookingId': bookingId,
        if (finishUrl != null && finishUrl.isNotEmpty) 'finishUrl': finishUrl,
      },
    );
    final data = response.data ?? const <String, dynamic>{};
    return PaymentInitResult(
      snapToken: _asString(data['snapToken']),
      redirectUrl: _asString(data['redirectUrl']),
      orderId: _asString(data['orderId']),
    );
  }

  Future<Profile> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/api/mobile/profile',
      data: {'fullName': fullName, 'phone': phone},
    );
    final data = response.data ?? const <String, dynamic>{};
    return _parseProfile(_asMap(data['profile']));
  }

  Future<void> cancelBooking(String bookingId) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/bookings/cancel',
      data: {'bookingId': bookingId},
    );
  }

  Future<void> expireBooking(String bookingId) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/bookings/expire',
      data: {'bookingId': bookingId},
    );
  }

  Future<RescheduleInitResult> initiateReschedule({
    required String bookingId,
    required String newFlightId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/reschedule/initiate',
      data: {'bookingId': bookingId, 'newFlightId': newFlightId},
    );
    final data = response.data ?? const <String, dynamic>{};
    return RescheduleInitResult(
      rescheduleId: _asString(data['reschedule_id']),
      amountDue: _asInt(data['amount_due']),
      requiresPayment: data['requires_payment'] == true,
      newTotal: _asInt(data['new_total']),
      priceDifference: _asInt(data['price_difference']),
      rescheduleFee: _asInt(data['reschedule_fee']),
    );
  }

  Future<ReschedulePaymentResult> payReschedule(String rescheduleId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/reschedule/pay',
      data: {'rescheduleId': rescheduleId},
    );
    final data = response.data ?? const <String, dynamic>{};
    final requiresPayment = data['requiresPayment'] != false;
    return ReschedulePaymentResult(
      requiresPayment: requiresPayment,
      snapToken: data['snapToken'] as String?,
      redirectUrl: data['redirectUrl'] as String?,
      orderId: data['orderId'] as String?,
    );
  }

  Future<void> cancelReschedule(String bookingId) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/reschedule/cancel',
      data: {'bookingId': bookingId},
    );
  }
}

Profile _parseProfile(Map<String, dynamic> json) {
  return Profile(
    id: _asString(json['id']),
    fullName: _asString(json['fullName']),
    email: _asString(json['email']),
    role: _parseUserRole(json['role']),
    avatarUrl: json['avatarUrl'] as String?,
    phone: json['phone'] as String?,
  );
}

Airport _parseAirport(Map<String, dynamic> json) {
  return Airport(
    id: _asString(json['id']),
    code: _asString(json['code']),
    name: _asString(json['name']),
    city: _asString(json['city']),
    country: (json['country'] as String?) ?? 'Indonesia',
  );
}

Airline _parseAirline(Map<String, dynamic> json) {
  return Airline(
    id: _asString(json['id']),
    code: _asString(json['code']),
    name: _asString(json['name']),
    logoUrl: json['logoUrl'] as String?,
  );
}

AircraftType? _parseSeatLayout(String flightId, Map<String, dynamic> json) {
  if (json.isEmpty) return null;
  return AircraftType(
    id: 'layout-$flightId',
    name: 'Seat Layout',
    columns: _asRawList(json['columns'])
        .map((value) => value == null ? null : _asString(value))
        .toList(),
    rows: _asList(json['rows']).map(_parseSeatLayoutRow).toList(),
  );
}

SeatLayoutRow _parseSeatLayoutRow(Map<String, dynamic> json) {
  return SeatLayoutRow(
    number: _asInt(json['number']),
    seatClass: _parseSeatClass(json['class'] ?? json['seatClass']),
    skip: _asRawList(json['skip']).map(_asString).toList(),
    extraLegroom: json['extraLegroom'] == true || json['extra_legroom'] == true,
  );
}

FlightSeat _parseFlightSeat(Map<String, dynamic> json) {
  return FlightSeat(
    id: _asString(json['id']),
    flightId: _asString(json['flight_id'] ?? json['flightId']),
    seatLabel: _asString(json['seat_label'] ?? json['seatLabel']),
    seatClass: _parseSeatClass(json['seat_class'] ?? json['seatClass']),
    seatType: _asString(json['seat_type'] ?? json['seatType']),
    rowNumber: _asInt(json['row_number'] ?? json['rowNumber']),
    columnLabel: _asString(json['column_label'] ?? json['columnLabel']),
    priceModifier: _asInt(json['price_modifier'] ?? json['priceModifier']),
    isAvailable: json['is_available'] == true || json['isAvailable'] == true,
    passengerId: (json['passenger_id'] ?? json['passengerId']) as String?,
  );
}

Flight _parseFlight(Map<String, dynamic> json) {
  return Flight(
    id: _asString(json['id']),
    airline: _parseAirline(_asMap(json['airline'])),
    aircraftType: null,
    flightNumber: _asString(json['flightNumber']),
    departureAirport: _parseAirport(_asMap(json['departureAirport'])),
    arrivalAirport: _parseAirport(_asMap(json['arrivalAirport'])),
    departureTime: _asDateTime(json['departureTime']),
    arrivalTime: _asDateTime(json['arrivalTime']),
    durationMinutes: _asInt(json['durationMinutes']),
    price: _asInt(json['price']),
    seatClass: _parseSeatClass(json['seatClass']),
    availableSeats: _asInt(json['availableSeats']),
  );
}

Booking _parseBooking(Map<String, dynamic> json) {
  return Booking(
    id: _asString(json['id']),
    userId: _asString(json['userId']),
    flight: _parseFlight(_asMap(json['flight'])),
    bookingCode: _asString(json['bookingCode']),
    status: _parseBookingStatus(json['status']),
    totalPrice: _asInt(json['totalPrice']),
    passengerCount: _asInt(json['passengerCount']),
    passengers: _asList(json['passengers']).map(_parsePassenger).toList(),
    contactEmail: json['contactEmail'] as String?,
    contactPhone: json['contactPhone'] as String?,
    payment: _parsePaymentOrNull(json['payment']),
    createdAt: _asDateTime(json['createdAt']),
    expiresAt: _asDateTimeOrNull(json['expiresAt']),
    rescheduleCount: _asInt(json['rescheduleCount']),
    creditBalance: _asInt(json['creditBalance']),
  );
}

Passenger _parsePassenger(Map<String, dynamic> json) {
  return Passenger(
    id: _asString(json['id']),
    fullName: _asString(json['fullName']),
    idType: _parseIdType(json['idType']),
    idNumber: json['idNumber'] as String?,
    seatNumber: json['seatNumber'] as String?,
  );
}

Payment? _parsePaymentOrNull(Object? value) {
  final json = _asMap(value);
  if (json.isEmpty) return null;
  return Payment(
    id: _asString(json['id']),
    bookingId: _asString(json['bookingId']),
    orderId: _asString(json['orderId']),
    grossAmount: _asInt(json['grossAmount']),
    status: _parsePaymentStatus(json['status']),
    snapToken: json['snapToken'] as String?,
    snapRedirectUrl: json['snapRedirectUrl'] as String?,
    paidAt: _asDateTimeOrNull(json['paidAt']),
  );
}

UserRole _parseUserRole(Object? value) {
  return value == 'admin' ? UserRole.admin : UserRole.user;
}

SeatClass _parseSeatClass(Object? value) {
  return value == 'business' ? SeatClass.business : SeatClass.economy;
}

BookingStatus _parseBookingStatus(Object? value) {
  switch (value) {
    case 'paid':
      return BookingStatus.paid;
    case 'cancelled':
      return BookingStatus.cancelled;
    case 'expired':
      return BookingStatus.expired;
    case 'rescheduling':
      return BookingStatus.rescheduling;
    case 'pending':
    default:
      return BookingStatus.pending;
  }
}

PaymentStatus _parsePaymentStatus(Object? value) {
  switch (value) {
    case 'settlement':
      return PaymentStatus.settlement;
    case 'capture':
      return PaymentStatus.capture;
    case 'deny':
      return PaymentStatus.deny;
    case 'cancel':
      return PaymentStatus.cancel;
    case 'expire':
      return PaymentStatus.expire;
    case 'failure':
      return PaymentStatus.failure;
    case 'pending':
    default:
      return PaymentStatus.pending;
  }
}

IdType _parseIdType(Object? value) {
  return value == 'paspor' ? IdType.paspor : IdType.ktp;
}

String _sortParam(SortOption sort) {
  switch (sort) {
    case SortOption.priceAsc:
      return 'price_asc';
    case SortOption.priceDesc:
      return 'price_desc';
    case SortOption.departureAsc:
      return 'departure_asc';
    case SortOption.durationAsc:
      return 'duration_asc';
  }
}

String _dateParam(DateTime date) {
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

String _monthParam(DateTime date) {
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}';
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

List<Map<String, dynamic>> _asList(Object? value) {
  if (value is List) return value.map(_asMap).toList();
  return const <Map<String, dynamic>>[];
}

List<Object?> _asRawList(Object? value) {
  if (value is List) return value;
  return const <Object?>[];
}

String _asString(Object? value) => value?.toString() ?? '';

DateTime _asDateTime(Object? value) {
  return _asDateTimeOrNull(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
}

DateTime? _asDateTimeOrNull(Object? value) {
  final text = value?.toString();
  if (text == null || text.isEmpty) return null;
  return DateTime.tryParse(text)?.toLocal();
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
