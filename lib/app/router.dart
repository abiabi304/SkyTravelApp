import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../features/auth/auth_screens.dart';
import '../features/user/user_screens.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final isLoggedIn = ValueNotifier(ref.read(appStateProvider).isLoggedIn);

  ref
    ..listen(
      appStateProvider.select((state) => state.isLoggedIn),
      (_, next) => isLoggedIn.value = next,
    )
    ..onDispose(isLoggedIn.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: isLoggedIn,
    redirect: (context, state) {
      final path = state.uri.path;
      final location = state.uri.toString();
      final loggingIn = path == '/login';

      if (!isLoggedIn.value && _isProtectedPath(path)) {
        return '/login?from=${Uri.encodeComponent(location)}';
      }

      if (isLoggedIn.value && loggingIn) {
        return _safeRedirectPath(state.uri.queryParameters['from']) ?? '/';
      }

      return null;
    },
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
          builder: (context, state) => BookingDetailScreen(
              bookingId: state.pathParameters['bookingId']!)),
      GoRoute(
          path: '/profile', builder: (context, state) => const ProfileScreen()),
      GoRoute(
          path: '/reschedule/:bookingId',
          builder: (context, state) =>
              RescheduleScreen(bookingId: state.pathParameters['bookingId']!)),
    ],
  );
});

bool _isProtectedPath(String path) {
  return path.startsWith('/booking/') ||
      path.startsWith('/payment/') ||
      path == '/my-bookings' ||
      path.startsWith('/my-bookings/') ||
      path == '/profile' ||
      path.startsWith('/reschedule/');
}

String? _safeRedirectPath(String? value) {
  if (value == null || value.isEmpty) return null;
  if (!value.startsWith('/') || value.startsWith('//')) return null;
  if (value.startsWith('/login')) return null;
  return value;
}
