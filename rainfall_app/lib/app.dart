// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/operator/map_gps_screen.dart';
import 'screens/operator/rainfall_entry_screen.dart';
import 'screens/operator/station_detail_screen.dart';
import 'screens/operator/offline_queue_screen.dart';
import 'screens/district/district_gis_screen.dart';
import 'screens/state_admin/state_gis_screen.dart';
import 'screens/profile/profile_screen.dart';

final _router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    // Auth guard happens in individual screens for MVP simplicity
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/station/:id',
        builder: (_, s) => StationDetailScreen(stationId: s.pathParameters['id']!)),
    GoRoute(path: '/map/:id',
        builder: (_, s) => MapGpsScreen(stationId: s.pathParameters['id']!)),
    GoRoute(path: '/rainfall-entry/:id',
        builder: (_, s) => RainfallEntryScreen(stationId: s.pathParameters['id']!)),
    GoRoute(path: '/offline-queue', builder: (_, __) => const OfflineQueueScreen()),
    GoRoute(path: '/district-gis', builder: (_, __) => const DistrictGisScreen()),
    GoRoute(path: '/state-gis', builder: (_, __) => const StateGisScreen()),
    GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
  ],
);

class RainfallApp extends ConsumerWidget {
  const RainfallApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Rainfall Monitor – Chhattisgarh',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
