import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_screens.dart';
import '../features/user/user_screens.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
        path: '/flights', builder: (context, state) => const FlightsScreen()),
    GoRoute(
        path: '/booking/:flightId',
        builder: (context, state) =>
            BookingScreen(flightId: state.pathParameters['flightId']!)),
    GoRoute(
        path: '/payment/:bookingId',
        builder: (context, state) =>
            PaymentScreen(bookingId: state.pathParameters['bookingId']!)),
    GoRoute(
        path: '/payment/status/:bookingId',
        builder: (context, state) =>
            PaymentScreen(bookingId: state.pathParameters['bookingId']!)),
    GoRoute(
        path: '/my-bookings',
        builder: (context, state) => const MyBookingsScreen()),
    GoRoute(
        path: '/my-bookings/:bookingId',
        builder: (context, state) =>
            BookingDetailScreen(bookingId: state.pathParameters['bookingId']!)),
    GoRoute(
        path: '/profile', builder: (context, state) => const ProfileScreen()),
    GoRoute(
        path: '/reschedule/:bookingId',
        builder: (context, state) =>
            RescheduleScreen(bookingId: state.pathParameters['bookingId']!)),
  ],
);

final appRouterProvider = Provider<GoRouter>((ref) => appRouter);
