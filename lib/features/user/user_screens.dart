import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/models.dart';
import '../../core/providers.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_scaffold.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final controller = ref.read(appStateProvider.notifier);
    final search = state.search;

    return AppScaffold(
      title: AppConstants.appName,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _HeroBanner(profileName: state.profile?.fullName),
          const SizedBox(height: 16),
          SectionCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionHeader(
                  title: 'Cari Penerbangan',
                  subtitle: 'Temukan tiket terbaik seperti di SkyTicket',
                  icon: Icons.search,
                ),
                const SizedBox(height: 16),
                _AirportDropdown(
                  label: 'Dari',
                  value: search.from,
                  airports: state.airports,
                  onChanged: (value) =>
                      controller.updateSearch(search.copyWith(from: value)),
                ),
                const SizedBox(height: 12),
                _AirportDropdown(
                  label: 'Ke',
                  value: search.to,
                  airports: state.airports,
                  onChanged: (value) =>
                      controller.updateSearch(search.copyWith(to: value)),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: search.departureDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      controller
                          .updateSearch(search.copyWith(departureDate: picked));
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                        labelText: 'Tanggal Keberangkatan'),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 18),
                        const SizedBox(width: 10),
                        Text(AppFormatters.date(search.departureDate)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<SeatClass>(
                  segments: const [
                    ButtonSegment(
                        value: SeatClass.economy,
                        icon: Icon(Icons.event_seat_outlined),
                        label: Text('Ekonomi')),
                    ButtonSegment(
                        value: SeatClass.business,
                        icon: Icon(Icons.airline_seat_recline_extra),
                        label: Text('Bisnis')),
                  ],
                  selected: {search.seatClass},
                  onSelectionChanged: (value) => controller
                      .updateSearch(search.copyWith(seatClass: value.first)),
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: search.passengers <= 1
                            ? null
                            : () => controller.updateSearch(search.copyWith(
                                passengers: search.passengers - 1)),
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text('${search.passengers} Orang',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            const Text('Penumpang',
                                style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed:
                            search.passengers >= AppConstants.maxPassengers
                                ? null
                                : () => controller.updateSearch(search.copyWith(
                                    passengers: search.passengers + 1)),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _submitSearch(context, search),
                  icon: const Icon(Icons.flight_takeoff),
                  label: const Text('Cari Penerbangan'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SectionHeader(
              title: 'Rute Populer',
              subtitle: 'Rekomendasi dari data mock SkyTicket',
              icon: Icons.local_fire_department_outlined),
          const SizedBox(height: 10),
          for (final flight in state.flights.take(3))
            FlightCard(flight: flight, compact: true),
        ],
      ),
    );
  }

  void _submitSearch(BuildContext context, SearchQuery search) {
    if (search.from == null || search.to == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih bandara asal dan tujuan')));
      return;
    }
    if (search.from == search.to) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Bandara asal dan tujuan tidak boleh sama')));
      return;
    }
    context.go('/flights');
  }
}

class FlightsScreen extends ConsumerStatefulWidget {
  const FlightsScreen({super.key});

  @override
  ConsumerState<FlightsScreen> createState() => _FlightsScreenState();
}

class _FlightsScreenState extends ConsumerState<FlightsScreen> {
  SortOption _sort = SortOption.departureAsc;
  final Set<String> _airlineIds = {};
  final Set<TimeFilter> _timeFilters = {};
  int? _maxPrice;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final controller = ref.read(appStateProvider.notifier);
    final baseFlights = controller.searchFlights(sort: _sort);
    final flights = controller.searchFlights(
      sort: _sort,
      airlineIds: _airlineIds,
      timeFilters: _timeFilters,
      maxPrice: _maxPrice,
    );
    final from = _airportById(state.airports, state.search.from);
    final to = _airportById(state.airports, state.search.to);
    final availableAirlines = _availableAirlines(baseFlights);
    final activeFilterCount =
        _airlineIds.length + _timeFilters.length + (_maxPrice == null ? 0 : 1);

    return AppScaffold(
      title: 'Penerbangan',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${from?.code ?? '-'} -> ${to?.code ?? '-'}',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(
                    '${AppFormatters.date(state.search.departureDate)} • ${state.search.passengers} penumpang • ${state.search.seatClass.label}'),
                const SizedBox(height: 12),
                _FlightFilterPanel(
                  airlines: availableAirlines,
                  selectedAirlineIds: _airlineIds,
                  selectedTimeFilters: _timeFilters,
                  maxPrice: _maxPrice,
                  sort: _sort,
                  onToggleAirline: _toggleAirline,
                  onToggleTime: _toggleTime,
                  onPriceChanged: (value) => setState(() => _maxPrice = value),
                  onSortChanged: (value) => setState(() => _sort = value),
                  onClear: _clearFilters,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text('${flights.length} penerbangan ditemukan',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ),
              if (activeFilterCount > 0)
                TextButton.icon(
                  onPressed: _clearFilters,
                  icon: const Icon(Icons.close, size: 18),
                  label: Text('Reset ($activeFilterCount)'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (flights.isEmpty)
            const SectionCard(
                child: Text(
                    'Tidak ada penerbangan untuk filter ini. Coba ubah maskapai, waktu, harga, tanggal, rute, atau kelas.'))
          else
            for (final flight in flights) FlightCard(flight: flight),
        ],
      ),
    );
  }

  List<Airline> _availableAirlines(List<Flight> flights) {
    final byId = <String, Airline>{};
    for (final flight in flights) {
      byId[flight.airline.id] = flight.airline;
    }
    return byId.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  void _toggleAirline(String airlineId) {
    setState(() {
      if (!_airlineIds.remove(airlineId)) {
        _airlineIds.add(airlineId);
      }
    });
  }

  void _toggleTime(TimeFilter filter) {
    setState(() {
      if (!_timeFilters.remove(filter)) {
        _timeFilters.add(filter);
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _airlineIds.clear();
      _timeFilters.clear();
      _maxPrice = null;
    });
  }
}

class _FlightFilterPanel extends StatelessWidget {
  const _FlightFilterPanel({
    required this.airlines,
    required this.selectedAirlineIds,
    required this.selectedTimeFilters,
    required this.maxPrice,
    required this.sort,
    required this.onToggleAirline,
    required this.onToggleTime,
    required this.onPriceChanged,
    required this.onSortChanged,
    required this.onClear,
  });

  final List<Airline> airlines;
  final Set<String> selectedAirlineIds;
  final Set<TimeFilter> selectedTimeFilters;
  final int? maxPrice;
  final SortOption sort;
  final ValueChanged<String> onToggleAirline;
  final ValueChanged<TimeFilter> onToggleTime;
  final ValueChanged<int?> onPriceChanged;
  final ValueChanged<SortOption> onSortChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    const priceOptions = [1000000, 1250000, 1500000, 2000000];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<SortOption>(
          initialValue: sort,
          decoration: const InputDecoration(
            labelText: 'Urutkan',
            prefixIcon: Icon(Icons.sort),
          ),
          items: [
            for (final option in SortOption.values)
              DropdownMenuItem(value: option, child: Text(_sortLabel(option)))
          ],
          onChanged: (value) {
            if (value != null) onSortChanged(value);
          },
        ),
        const SizedBox(height: 14),
        Text('Maskapai', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        if (airlines.isEmpty)
          Text('Belum ada maskapai pada hasil dasar.',
              style: Theme.of(context).textTheme.bodySmall)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final airline in airlines)
                FilterChip(
                  avatar: CircleAvatar(
                    child: Text(airline.code,
                        style: const TextStyle(fontSize: 10)),
                  ),
                  label: Text(airline.name),
                  selected: selectedAirlineIds.contains(airline.id),
                  onSelected: (_) => onToggleAirline(airline.id),
                ),
            ],
          ),
        const SizedBox(height: 14),
        Text('Waktu berangkat', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final filter in TimeFilter.values)
              FilterChip(
                avatar: Icon(_timeFilterIcon(filter), size: 18),
                label: Text(_timeFilterLabel(filter)),
                selected: selectedTimeFilters.contains(filter),
                onSelected: (_) => onToggleTime(filter),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Text('Harga maksimal', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Semua harga'),
              selected: maxPrice == null,
              onSelected: (_) => onPriceChanged(null),
            ),
            for (final price in priceOptions)
              ChoiceChip(
                label: Text('≤ ${AppFormatters.rupiah(price)}'),
                selected: maxPrice == price,
                onSelected: (_) => onPriceChanged(price),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Hapus filter'),
          ),
        ),
      ],
    );
  }
}

class FlightCard extends StatelessWidget {
  const FlightCard({super.key, required this.flight, this.compact = false});
  final Flight flight;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SectionCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.go('/booking/${flight.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.12),
                    foregroundColor: color,
                    child: Text(flight.airline.code,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(flight.airline.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        Text(
                            '${flight.flightNumber} • ${flight.seatClass.label}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  _StatusPill(
                      label: '${flight.availableSeats} kursi',
                      color: Colors.green),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                      child: _AirportTime(
                          code: flight.departureAirport.code,
                          city: flight.departureAirport.city,
                          time: AppFormatters.time(flight.departureTime))),
                  Expanded(
                    child: Column(
                      children: [
                        Text(AppFormatters.duration(flight.durationMinutes),
                            style: Theme.of(context).textTheme.labelSmall),
                        const SizedBox(height: 4),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Divider(
                                color: color.withValues(alpha: 0.5),
                                thickness: 1.5),
                            Icon(Icons.flight_takeoff, size: 18, color: color),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(AppFormatters.shortDate(flight.departureTime),
                            style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  ),
                  Expanded(
                      child: _AirportTime(
                          code: flight.arrivalAirport.code,
                          city: flight.arrivalAirport.city,
                          time: AppFormatters.time(flight.arrivalTime),
                          alignEnd: true)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Mulai dari',
                            style: TextStyle(fontSize: 12)),
                        Text(AppFormatters.rupiah(flight.price),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                    fontWeight: FontWeight.bold, color: color)),
                      ],
                    ),
                  ),
                  if (!compact)
                    FilledButton(
                        onPressed: () => context.go('/booking/${flight.id}'),
                        child: const Text('Pilih'))
                  else
                    const Icon(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.flightId});
  final String flightId;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _idNumber = TextEditingController(text: '3174090101010001');
  final _email = TextEditingController();
  final _phone = TextEditingController();
  IdType _idType = IdType.ktp;
  String? _selectedSeatLabel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = ref.read(appStateProvider).profile;
    if (profile != null && _fullName.text.isEmpty) {
      _fullName.text = profile.fullName;
      _email.text = profile.email;
      _phone.text = profile.phone ?? '081234567890';
    }
  }

  @override
  void dispose() {
    _fullName.dispose();
    _idNumber.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(appStateProvider.notifier);
    final state = ref.watch(appStateProvider);
    final flight = controller.flightById(widget.flightId);
    if (!state.isLoggedIn) return const _LoginRequired();
    if (flight == null) {
      return const _NotFound(message: 'Penerbangan tidak ditemukan');
    }

    final seats = controller.seatsForFlight(flight.id);
    final selectedSeat = _seatByLabel(seats, _selectedSeatLabel);
    final seatModifier = selectedSeat?.priceModifier ?? 0;
    final totalPrice = (flight.price + seatModifier).toInt();

    return AppScaffold(
      title: 'Pesan Tiket',
      showBack: true,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            FlightCard(flight: flight, compact: true),
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _StepBadge(number: '1', title: 'Data Penumpang'),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _fullName,
                      decoration: const InputDecoration(
                          labelText: 'Nama lengkap',
                          prefixIcon: Icon(Icons.person_outline)),
                      validator: AppValidators.passengerName),
                  const SizedBox(height: 12),
                  SegmentedButton<IdType>(
                    segments: const [
                      ButtonSegment(value: IdType.ktp, label: Text('KTP')),
                      ButtonSegment(value: IdType.paspor, label: Text('Paspor'))
                    ],
                    selected: {_idType},
                    onSelectionChanged: (value) =>
                        setState(() => _idType = value.first),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _idNumber,
                      decoration: const InputDecoration(
                          labelText: 'Nomor identitas',
                          prefixIcon: Icon(Icons.badge_outlined)),
                      validator: AppValidators.idNumber),
                  const Divider(height: 28),
                  const _StepBadge(number: '2', title: 'Kontak'),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                          labelText: 'Email kontak',
                          prefixIcon: Icon(Icons.email_outlined)),
                      validator: AppValidators.email),
                  const SizedBox(height: 12),
                  TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          labelText: 'Nomor telepon',
                          prefixIcon: Icon(Icons.phone_outlined),
                          hintText: '081234567890'),
                      validator: AppValidators.indonesianPhone),
                  const Divider(height: 28),
                  const _StepBadge(number: '3', title: 'Pilih Kursi'),
                  const SizedBox(height: 12),
                  _SeatMap(
                    flight: flight,
                    seats: seats,
                    selectedSeatLabel: _selectedSeatLabel,
                    onSeatSelected: (seat) =>
                        setState(() => _selectedSeatLabel = seat?.seatLabel),
                  ),
                  const Divider(height: 28),
                  const _StepBadge(number: '4', title: 'Ringkasan'),
                  const SizedBox(height: 12),
                  _InfoRow(
                      icon: Icons.event_seat_outlined,
                      label: 'Seat',
                      value: _selectedSeatLabel ?? 'Belum dipilih'),
                  _InfoRow(
                      icon: Icons.people_outline,
                      label: 'Penumpang',
                      value: '1 orang'),
                  _InfoRow(
                      icon: Icons.airplane_ticket_outlined,
                      label: 'Harga tiket',
                      value: AppFormatters.rupiah(flight.price)),
                  _InfoRow(
                      icon: Icons.airline_seat_recline_extra,
                      label: 'Tambahan seat',
                      value: AppFormatters.rupiah(seatModifier)),
                  _InfoRow(
                      icon: Icons.payments_outlined,
                      label: 'Total',
                      value: AppFormatters.rupiah(totalPrice)),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                      onPressed: () => _confirmBooking(context, controller,
                          flight, selectedSeat, totalPrice),
                      icon: const Icon(Icons.lock_outline),
                      label: Text(
                          'Konfirmasi & Bayar ${AppFormatters.rupiah(totalPrice)}')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  FlightSeat? _seatByLabel(List<FlightSeat> seats, String? label) {
    if (label == null) return null;
    for (final seat in seats) {
      if (seat.seatLabel == label) {
        return seat;
      }
    }
    return null;
  }

  Future<void> _confirmBooking(BuildContext context, AppController controller,
      Flight flight, FlightSeat? selectedSeat, int totalPrice) async {
    if (!_formKey.currentState!.validate()) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pesanan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${flight.airline.name} • ${flight.flightNumber}'),
            Text(
                '${flight.departureAirport.code} -> ${flight.arrivalAirport.code}'),
            Text('Penumpang: ${_fullName.text.trim()}'),
            Text('Seat: ${selectedSeat?.seatLabel ?? 'Otomatis'}'),
            Text('Total: ${AppFormatters.rupiah(totalPrice)}'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => context.pop(false), child: const Text('Batal')),
          FilledButton(
              onPressed: () => context.pop(true),
              child: const Text('Buat Booking'))
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final booking = controller.createBooking(
      flight: flight,
      passengers: [
        PassengerInput(
            fullName: _fullName.text.trim(),
            idType: _idType,
            idNumber: _idNumber.text.trim(),
            seatNumber: selectedSeat?.seatLabel)
      ],
      contactEmail: _email.text.trim(),
      contactPhone: _phone.text.trim(),
    );
    context.go('/payment/${booking.id}');
  }
}

class _SeatMap extends StatelessWidget {
  const _SeatMap(
      {required this.flight,
      required this.seats,
      required this.selectedSeatLabel,
      required this.onSeatSelected});
  final Flight flight;
  final List<FlightSeat> seats;
  final String? selectedSeatLabel;
  final ValueChanged<FlightSeat?> onSeatSelected;

  @override
  Widget build(BuildContext context) {
    final classSeats =
        seats.where((seat) => seat.seatClass == flight.seatClass).toList()
          ..sort((a, b) {
            final row = a.rowNumber.compareTo(b.rowNumber);
            if (row != 0) return row;
            return a.columnLabel.compareTo(b.columnLabel);
          });

    if (classSeats.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16)),
        child: const Text(
            'Seat map belum tersedia. Kursi akan ditentukan otomatis.'),
      );
    }

    final rows = <int>{for (final seat in classSeats) seat.rowNumber}.toList()
      ..sort();
    final columns =
        flight.aircraftType?.columns ?? ['A', 'B', 'C', null, 'D', 'E', 'F'];

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            Icon(Icons.flight, color: Theme.of(context).colorScheme.primary),
            Text('Depan Pesawat',
                style: Theme.of(context).textTheme.labelMedium)
          ]),
        ),
        const SizedBox(height: 12),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                    width: 26,
                    child: Text('$row',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall)),
                for (final column in columns)
                  if (column == null)
                    const SizedBox(width: 18)
                  else
                    _SeatButton(
                        seat: _seatAt(classSeats, row, column),
                        selected: selectedSeatLabel == '$row$column',
                        onSeatSelected: onSeatSelected),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: const [
            _SeatLegend(
                color: Colors.white,
                borderColor: Color(0xFF0284C7),
                label: 'Tersedia'),
            _SeatLegend(color: Color(0xFF0284C7), label: 'Dipilih'),
            _SeatLegend(color: Color(0xFFE2E8F0), label: 'Terisi'),
            _SeatLegend(
                color: Color(0xFFFFF7ED),
                borderColor: Color(0xFFF97316),
                label: 'Extra'),
          ],
        ),
      ],
    );
  }

  FlightSeat? _seatAt(List<FlightSeat> seats, int row, String column) {
    for (final seat in seats) {
      if (seat.rowNumber == row && seat.columnLabel == column) return seat;
    }
    return null;
  }
}

class _SeatButton extends StatelessWidget {
  const _SeatButton(
      {required this.seat,
      required this.selected,
      required this.onSeatSelected});
  final FlightSeat? seat;
  final bool selected;
  final ValueChanged<FlightSeat?> onSeatSelected;

  @override
  Widget build(BuildContext context) {
    final isAvailable = seat?.isAvailable ?? false;
    final isExtra = (seat?.priceModifier ?? 0) > 0;
    final primary = Theme.of(context).colorScheme.primary;
    Color background;
    Color border;
    Color foreground;

    if (!isAvailable) {
      background = const Color(0xFFE2E8F0);
      border = const Color(0xFFE2E8F0);
      foreground = Colors.grey;
    } else if (selected) {
      background = primary;
      border = primary;
      foreground = Colors.white;
    } else if (isExtra) {
      background = const Color(0xFFFFF7ED);
      border = const Color(0xFFF97316);
      foreground = const Color(0xFFC2410C);
    } else {
      background = Colors.white;
      border = primary;
      foreground = primary;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Tooltip(
        message: seat == null
            ? 'Tidak tersedia'
            : '${seat!.seatLabel}${isExtra ? ' +${AppFormatters.rupiah(seat!.priceModifier)}' : ''}',
        child: InkWell(
          key: ValueKey(
              'seat-${seat?.flightId ?? 'none'}-${seat?.seatLabel ?? 'none'}'),
          borderRadius: BorderRadius.circular(10),
          onTap:
              isAvailable ? () => onSeatSelected(selected ? null : seat) : null,
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: background,
                border: Border.all(color: border, width: 1.5),
                borderRadius: BorderRadius.circular(10)),
            child: Text(seat?.columnLabel ?? '-',
                style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ),
        ),
      ),
    );
  }
}

class _SeatLegend extends StatelessWidget {
  const _SeatLegend(
      {required this.color, required this.label, this.borderColor});
  final Color color;
  final Color? borderColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
                color: color,
                border: Border.all(color: borderColor ?? color),
                borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    final controller = ref.read(appStateProvider.notifier);
    final booking = controller.bookingById(widget.bookingId);
    if (booking == null ||
        booking.expiresAt == null ||
        booking.status != BookingStatus.pending) {
      if (mounted) setState(() => _remaining = Duration.zero);
      return;
    }
    final now = DateTime.now();
    final remaining = booking.expiresAt!.difference(now);
    if (remaining.isNegative || remaining == Duration.zero) {
      controller.expireOverdueBookings(now: now);
      if (mounted) setState(() => _remaining = Duration.zero);
      return;
    }
    if (mounted) setState(() => _remaining = remaining);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(appStateProvider.notifier);
    final booking = ref
        .watch(appStateProvider)
        .bookings
        .where((item) => item.id == widget.bookingId)
        .firstOrNull;
    if (booking == null) {
      return const _NotFound(message: 'Booking tidak ditemukan');
    }
    final isExpired = booking.status == BookingStatus.expired;
    final isPending = booking.status == BookingStatus.pending;

    return AppScaffold(
      title: 'Pembayaran',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _PaymentHeader(booking: booking),
          const SizedBox(height: 12),
          _CountdownCard(
              remaining: _remaining,
              isExpired: isExpired,
              isPending: isPending),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionHeader(
                    title: 'Detail Pembayaran',
                    subtitle: 'Simulasi Midtrans Snap untuk mode mock',
                    icon: Icons.credit_card),
                const SizedBox(height: 12),
                _InfoRow(
                    icon: Icons.confirmation_number_outlined,
                    label: 'Kode booking',
                    value: booking.bookingCode),
                _InfoRow(
                    icon: Icons.flight_takeoff,
                    label: 'Rute',
                    value:
                        '${booking.flight.departureAirport.code} -> ${booking.flight.arrivalAirport.code}'),
                _InfoRow(
                    icon: Icons.payments_outlined,
                    label: 'Total',
                    value: AppFormatters.rupiah(booking.totalPrice)),
                if (booking.expiresAt != null)
                  _InfoRow(
                      icon: Icons.timer_outlined,
                      label: 'Batas bayar',
                      value: AppFormatters.time(booking.expiresAt!)),
                _InfoRow(
                    icon: Icons.info_outline,
                    label: 'Status',
                    value: booking.status.label),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: isPending && !isExpired
                      ? () {
                          controller.markBookingPaid(booking.id);
                          context.go('/my-bookings/${booking.id}');
                        }
                      : null,
                  icon: const Icon(Icons.verified_outlined),
                  label: Text(isExpired
                      ? 'Booking Kedaluwarsa'
                      : 'Simulasikan Pembayaran Berhasil'),
                ),
                if (isExpired) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => context.go('/flights'),
                    icon: const Icon(Icons.search),
                    label: const Text('Cari penerbangan lain'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CountdownCard extends StatelessWidget {
  const _CountdownCard(
      {required this.remaining,
      required this.isExpired,
      required this.isPending});
  final Duration remaining;
  final bool isExpired;
  final bool isPending;

  @override
  Widget build(BuildContext context) {
    final color =
        isExpired ? Colors.red : Theme.of(context).colorScheme.primary;
    final text = isExpired
        ? 'Waktu pembayaran habis'
        : isPending
            ? _formatRemaining(remaining)
            : 'Pembayaran selesai';
    final subtitle = isExpired
        ? 'Booking otomatis menjadi expired sesuai aturan SkyTicket.'
        : isPending
            ? 'Selesaikan pembayaran sebelum timer berakhir.'
            : 'Terima kasih, e-ticket sudah tersedia.';

    return SectionCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            foregroundColor: color,
            child: Icon(
                isExpired ? Icons.timer_off_outlined : Icons.timer_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold, color: color)),
                Text(subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatRemaining(Duration value) {
    final safe = value.isNegative ? Duration.zero : value;
    final minutes = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = safe.inHours;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }
}

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    if (!state.isLoggedIn) return const _LoginRequired();
    return AppScaffold(
      title: 'Pesanan Saya',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const _SectionHeader(
              title: 'Riwayat Pesanan',
              subtitle: 'Kelola tiket dan e-ticket Anda',
              icon: Icons.confirmation_number_outlined),
          const SizedBox(height: 12),
          if (state.bookings.isEmpty)
            const SectionCard(child: Text('Belum ada pesanan.')),
          for (final booking in state.bookings)
            _BookingListCard(booking: booking),
        ],
      ),
    );
  }
}

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(appStateProvider.notifier);
    final booking = controller.bookingById(bookingId);
    if (booking == null) {
      return const _NotFound(message: 'Booking tidak ditemukan');
    }
    return AppScaffold(
      title: 'E-Ticket',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 8))
                ]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.flight_takeoff, color: Color(0xFF0284C7)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(booking.bookingCode,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold))),
                  _StatusPill(
                      label: booking.status.label,
                      color: _statusColor(booking.status))
                ]),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(
                      child: _AirportTime(
                          code: booking.flight.departureAirport.code,
                          city: booking.flight.departureAirport.city,
                          time: AppFormatters.time(
                              booking.flight.departureTime))),
                  const Icon(Icons.arrow_forward),
                  Expanded(
                      child: _AirportTime(
                          code: booking.flight.arrivalAirport.code,
                          city: booking.flight.arrivalAirport.city,
                          time: AppFormatters.time(booking.flight.arrivalTime),
                          alignEnd: true))
                ]),
                const Divider(height: 30),
                for (final passenger in booking.passengers)
                  _InfoRow(
                      icon: Icons.person_outline,
                      label: 'Penumpang',
                      value:
                          '${passenger.fullName} • Kursi ${passenger.seatNumber ?? '-'}'),
                _InfoRow(
                    icon: Icons.payments_outlined,
                    label: 'Total',
                    value: AppFormatters.rupiah(booking.totalPrice)),
                const SizedBox(height: 16),
                if (booking.status == BookingStatus.pending)
                  FilledButton(
                      onPressed: () => context.go('/payment/${booking.id}'),
                      child: const Text('Lanjut Bayar')),
                if (booking.status == BookingStatus.paid)
                  OutlinedButton.icon(
                      onPressed: () => context.go('/reschedule/${booking.id}'),
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text('Reschedule')),
                if (booking.status == BookingStatus.pending)
                  TextButton(
                      onPressed: () => controller.cancelBooking(booking.id),
                      child: const Text('Batalkan Pesanan')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final profile = ref.read(appStateProvider).profile;
    if (profile != null) {
      _fullName.text = profile.fullName;
      _phone.text = profile.phone ?? '';
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(appStateProvider).profile;
    if (profile == null) return const _LoginRequired();

    return AppScaffold(
      title: 'Profil',
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SectionCard(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(Icons.person,
                        size: 44, color: Theme.of(context).colorScheme.primary),
                  ),
                  const SizedBox(height: 12),
                  Text(profile.email,
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _fullName,
                    decoration: const InputDecoration(
                        labelText: 'Nama lengkap',
                        prefixIcon: Icon(Icons.person_outline)),
                    validator: AppValidators.profileName,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'Nomor telepon',
                        prefixIcon: Icon(Icons.phone_outlined),
                        hintText: '081234567890'),
                    validator: AppValidators.indonesianPhone,
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                      icon: Icons.shield_outlined,
                      label: 'Role app',
                      value: 'User'),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _saveProfile(context, profile),
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Simpan Profil'),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      ref.read(appStateProvider.notifier).logout();
                      context.go('/');
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Keluar'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const SectionCard(
              child: Text(
                  'Avatar upload dari website menggunakan file input dan Supabase Storage. Di app Flutter fitur upload native membutuhkan package file picker/image picker tambahan.'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProfile(BuildContext context, Profile profile) {
    if (!_formKey.currentState!.validate()) return;
    ref.read(appStateProvider.notifier).updateProfile(
          profile.copyWith(
            fullName: _fullName.text.trim(),
            phone: _phone.text.trim(),
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui')));
  }
}

class RescheduleScreen extends ConsumerWidget {
  const RescheduleScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(appStateProvider.notifier);
    final state = ref.watch(appStateProvider);
    final booking = controller.bookingById(bookingId);
    if (booking == null) {
      return const _NotFound(message: 'Booking tidak ditemukan');
    }

    final eligibilityMessage = _rescheduleBlockReason(booking);
    final replacements = state.flights
        .where((flight) =>
            flight.id != booking.flight.id &&
            flight.departureAirport.id == booking.flight.departureAirport.id &&
            flight.arrivalAirport.id == booking.flight.arrivalAirport.id &&
            flight.seatClass == booking.flight.seatClass &&
            flight.departureTime.isAfter(DateTime.now()))
        .toList();

    return AppScaffold(
      title: 'Reschedule',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionHeader(
                    title: 'Ubah Jadwal',
                    subtitle:
                        'Pilih penerbangan pengganti dengan rute dan kelas yang sama',
                    icon: Icons.swap_horiz),
                const SizedBox(height: 12),
                _InfoRow(
                    icon: Icons.confirmation_number_outlined,
                    label: 'Booking',
                    value: booking.bookingCode),
                _InfoRow(
                    icon: Icons.flight_takeoff,
                    label: 'Rute',
                    value:
                        '${booking.flight.departureAirport.code} -> ${booking.flight.arrivalAirport.code}'),
                _InfoRow(
                    icon: Icons.event_seat_outlined,
                    label: 'Kelas',
                    value: booking.flight.seatClass.label),
                _InfoRow(
                    icon: Icons.repeat,
                    label: 'Reschedule',
                    value:
                        '${booking.rescheduleCount}/${AppConstants.maxReschedules} kali'),
                _InfoRow(
                    icon: Icons.payments_outlined,
                    label: 'Biaya admin',
                    value: AppFormatters.rupiah(AppConstants.rescheduleFee)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (eligibilityMessage != null)
            SectionCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                  const SizedBox(width: 10),
                  Expanded(child: Text(eligibilityMessage)),
                ],
              ),
            )
          else if (replacements.isEmpty)
            const SectionCard(
                child: Text(
                    'Belum ada penerbangan pengganti untuk rute dan kelas yang sama.'))
          else ...[
            Text('Pilih penerbangan baru',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            for (final flight in replacements)
              _RescheduleFlightCard(
                booking: booking,
                flight: flight,
                quote: controller.quoteReschedule(booking, flight),
                onConfirm: () =>
                    _confirmReschedule(context, controller, booking, flight),
              ),
          ],
        ],
      ),
    );
  }

  String? _rescheduleBlockReason(Booking booking) {
    if (booking.status != BookingStatus.paid) {
      return 'Hanya booking dengan status lunas yang dapat di-reschedule.';
    }
    if (booking.rescheduleCount >= AppConstants.maxReschedules) {
      return 'Booking ini sudah mencapai batas maksimal ${AppConstants.maxReschedules} kali reschedule.';
    }
    final hoursBeforeDeparture =
        booking.flight.departureTime.difference(DateTime.now()).inHours;
    if (hoursBeforeDeparture < 24) {
      return 'Reschedule hanya dapat dilakukan minimal 24 jam sebelum keberangkatan.';
    }
    return null;
  }

  Future<void> _confirmReschedule(BuildContext context,
      AppController controller, Booking booking, Flight newFlight) async {
    final quote = controller.quoteReschedule(booking, newFlight);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Reschedule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Penerbangan baru: ${newFlight.flightNumber}'),
            Text(
                'Tanggal: ${AppFormatters.shortDate(newFlight.departureTime)} ${AppFormatters.time(newFlight.departureTime)}'),
            const SizedBox(height: 8),
            Text(
                'Selisih harga: ${AppFormatters.rupiah(quote.priceDifference)}'),
            Text(
                'Biaya reschedule: ${AppFormatters.rupiah(quote.rescheduleFee)}'),
            Text('Harus dibayar: ${AppFormatters.rupiah(quote.amountDue)}'),
            if (quote.credit > 0)
              Text('Credit balance: ${AppFormatters.rupiah(quote.credit)}'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => context.pop(false), child: const Text('Batal')),
          FilledButton(
              onPressed: () => context.pop(true),
              child: const Text('Konfirmasi')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    controller.completeReschedule(booking, newFlight);
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reschedule berhasil diperbarui')));
    context.go('/my-bookings/${booking.id}');
  }
}

class _RescheduleFlightCard extends StatelessWidget {
  const _RescheduleFlightCard(
      {required this.booking,
      required this.flight,
      required this.quote,
      required this.onConfirm});
  final Booking booking;
  final Flight flight;
  final RescheduleQuote quote;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(child: Text(flight.airline.code)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${flight.airline.name} • ${flight.flightNumber}',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    Text(
                        '${AppFormatters.shortDate(flight.departureTime)} • ${AppFormatters.time(flight.departureTime)}'),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _InfoRow(
              icon: Icons.compare_arrows,
              label: 'Selisih harga',
              value: AppFormatters.rupiah(quote.priceDifference)),
          _InfoRow(
              icon: Icons.receipt_long_outlined,
              label: 'Fee',
              value: AppFormatters.rupiah(quote.rescheduleFee)),
          _InfoRow(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Credit',
              value: AppFormatters.rupiah(quote.credit)),
          _InfoRow(
              icon: Icons.payments_outlined,
              label: 'Amount due',
              value: AppFormatters.rupiah(quote.amountDue)),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onConfirm,
            icon: const Icon(Icons.check_circle_outline),
            label: Text(quote.amountDue > 0
                ? 'Pilih & Bayar ${AppFormatters.rupiah(quote.amountDue)}'
                : 'Pilih Penerbangan Ini'),
          ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({this.profileName});
  final String? profileName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF0284C7), Color(0xFF0369A1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF0284C7).withValues(alpha: 0.28),
              blurRadius: 24,
              offset: const Offset(0, 12))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
                child: Text(
                    profileName == null
                        ? 'Halo, mau terbang ke mana?'
                        : 'Halo, ${profileName!.split(' ').first}',
                    style: const TextStyle(color: Colors.white70))),
            const Icon(Icons.cloud, color: Colors.white70)
          ]),
          const SizedBox(height: 12),
          Text('Terbang lebih mudah bersama SkyTravel',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
              'Cari penerbangan, pesan tiket, bayar, dan kelola e-ticket dari satu aplikasi.',
              style: TextStyle(color: Colors.white)),
          const SizedBox(height: 18),
          const Row(children: [
            _HeroMetric(value: '15m', label: 'Bayar'),
            SizedBox(width: 12),
            _HeroMetric(value: '2x', label: 'Reschedule'),
            SizedBox(width: 12),
            _HeroMetric(value: '24h', label: 'Batas ubah')
          ]),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12))
        ]),
      ),
    );
  }
}

class _PaymentHeader extends StatelessWidget {
  const _PaymentHeader({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_clock, color: Colors.white, size: 34),
          const SizedBox(height: 12),
          const Text('Selesaikan Pembayaran',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(AppFormatters.rupiah(booking.totalPrice),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text(
              'Booking pending akan kedaluwarsa otomatis sesuai aturan SkyTicket.',
              style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _BookingListCard extends StatelessWidget {
  const _BookingListCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(child: Text(booking.flight.airline.code)),
        title: Text(booking.bookingCode,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
            '${booking.flight.departureAirport.code} -> ${booking.flight.arrivalAirport.code}\n${AppFormatters.shortDate(booking.flight.departureTime)} • ${booking.status.label}'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/my-bookings/${booking.id}'),
      ),
    );
  }
}

class _AirportDropdown extends StatelessWidget {
  const _AirportDropdown(
      {required this.label,
      required this.value,
      required this.airports,
      required this.onChanged});
  final String label;
  final String? value;
  final List<Airport> airports;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: const InputDecoration(
          labelText: 'Bandara', prefixIcon: Icon(Icons.flight)),
      items: [
        for (final airport in airports)
          DropdownMenuItem(
              value: airport.id,
              child: Text('${airport.city} (${airport.code})'))
      ],
      onChanged: onChanged,
    );
  }
}

class _AirportTime extends StatelessWidget {
  const _AirportTime(
      {required this.code,
      required this.city,
      required this.time,
      this.alignEnd = false});
  final String code;
  final String city;
  final String time;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(time,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        Text(code, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(city,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall)
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
        Flexible(
            flex: 2,
            child: Text(value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.w600)))
      ]),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(
      {required this.title, required this.subtitle, required this.icon});
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(icon, color: Theme.of(context).colorScheme.primary)),
      const SizedBox(width: 12),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall)
      ]))
    ]);
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({required this.number, required this.title});
  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      CircleAvatar(radius: 14, child: Text(number)),
      const SizedBox(width: 8),
      Text(title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold))
    ]);
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999)),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.bold)));
  }
}

String _sortLabel(SortOption option) {
  switch (option) {
    case SortOption.priceAsc:
      return 'Harga termurah';
    case SortOption.priceDesc:
      return 'Harga termahal';
    case SortOption.departureAsc:
      return 'Berangkat paling awal';
    case SortOption.durationAsc:
      return 'Durasi tercepat';
  }
}

String _timeFilterLabel(TimeFilter filter) {
  switch (filter) {
    case TimeFilter.pagi:
      return 'Pagi (05:00-11:59)';
    case TimeFilter.siang:
      return 'Siang (12:00-17:59)';
    case TimeFilter.malam:
      return 'Malam (18:00-04:59)';
  }
}

IconData _timeFilterIcon(TimeFilter filter) {
  switch (filter) {
    case TimeFilter.pagi:
      return Icons.wb_sunny_outlined;
    case TimeFilter.siang:
      return Icons.wb_twilight_outlined;
    case TimeFilter.malam:
      return Icons.nights_stay_outlined;
  }
}

class _LoginRequired extends StatelessWidget {
  const _LoginRequired();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Login Diperlukan',
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.lock_outline,
                size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text('Silakan login untuk melanjutkan.',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            FilledButton(
                onPressed: () => context.go('/login'),
                child: const Text('Login'))
          ]),
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => AppScaffold(
      title: 'Tidak ditemukan', child: Center(child: Text(message)));
}

Airport? _airportById(List<Airport> airports, String? id) {
  for (final airport in airports) {
    if (airport.id == id) {
      return airport;
    }
  }
  return null;
}

Color _statusColor(BookingStatus status) {
  switch (status) {
    case BookingStatus.pending:
      return Colors.orange;
    case BookingStatus.paid:
      return Colors.green;
    case BookingStatus.cancelled:
      return Colors.red;
    case BookingStatus.expired:
      return Colors.grey;
    case BookingStatus.rescheduling:
      return Colors.blue;
  }
}
