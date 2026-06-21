import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:skytravelapp/app/app.dart';
import 'package:skytravelapp/app/router.dart';
import 'package:skytravelapp/core/models.dart';
import 'package:skytravelapp/core/providers.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('SkyTravel app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SkyTravelApp()));
    await tester.pumpAndSettle();

    expect(find.text('SkyTravel App'), findsWidgets);
    expect(find.text('Cari Penerbangan'), findsWidgets);
  });

  testWidgets('protected bottom navigation redirects to login then returns',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SkyTravelApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();

    expect(find.text('Login SkyTravel'), findsOneWidget);
    expect(find.text('Masuk untuk memesan penerbangan'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Pesanan'), findsOneWidget);
    expect(find.text('SKY240601'), findsOneWidget);
  });

  testWidgets('direct protected route redirects to login then original route',
      (WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SkyTravelApp(),
      ),
    );
    await tester.pumpAndSettle();

    container.read(appRouterProvider).go('/booking/flt-1');
    await tester.pumpAndSettle();

    expect(find.text('Login SkyTravel'), findsOneWidget);
    expect(find.text('Masuk untuk memesan penerbangan'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Pesan Tiket'), findsWidgets);
    expect(find.text('Data Penumpang'), findsOneWidget);
    expect(find.text('Garuda Indonesia'), findsWidgets);
  });

  testWidgets('seat map ignores unavailable seats and applies extra seat price',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SkyTravelApp(),
      ),
    );
    await tester.pumpAndSettle();

    container.read(appStateProvider.notifier).loginUser();
    container.read(appRouterProvider).go('/booking/flt-1');
    await tester.pumpAndSettle();

    final unavailableSeat = find.byKey(const ValueKey('seat-flt-1-10B'));
    final extraSeat = find.byKey(const ValueKey('seat-flt-1-10A'));

    await tester.ensureVisible(unavailableSeat);
    await tester.tap(unavailableSeat);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(FilledButton, 'Konfirmasi & Bayar Rp1.250.000'),
      findsOneWidget,
    );

    await tester.ensureVisible(extraSeat);
    await tester.tap(extraSeat);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(find.text('10A'), findsWidgets);
    expect(find.text('Rp75.000'), findsWidgets);
    expect(
      find.widgetWithText(FilledButton, 'Konfirmasi & Bayar Rp1.325.000'),
      findsOneWidget,
    );

    await tester.tap(
      find.widgetWithText(FilledButton, 'Konfirmasi & Bayar Rp1.325.000'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Booking'));
    await tester.pumpAndSettle();

    final createdBooking = container.read(appStateProvider).bookings.first;
    expect(createdBooking.status, BookingStatus.pending);
    expect(createdBooking.passengers.single.seatNumber, '10A');
    expect(createdBooking.totalPrice, 1325000);
    expect(createdBooking.payment?.grossAmount, 1325000);
  });
}
