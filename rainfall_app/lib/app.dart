// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_scaffold.dart';
// Note: individual screens are now tabs in MainScaffold

final _router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    // Auth guard is handled internally by screens for MVP
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/home', builder: (_, __) => const MainScaffold()),
    // Drill down routes (future)
    // GoRoute(path: '/station/:id', ...)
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
