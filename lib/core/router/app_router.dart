import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/setup_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/entry/add_edit_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../data/models/password_entry.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: authState, // écoute les changements d'auth
    redirect: (context, state) {
      final isSetup = authState.isSetupComplete;
      final isAuthenticated = authState.isAuthenticated;

      // si pas setup -> go setup
      if (!isSetup && state.matchedLocation != '/setup') return '/setup';

      // si setup mais pas auth -> go login
      if (isSetup && !isAuthenticated && state.matchedLocation != '/login') {
        return '/login';
      }

      // si auth et sur login -> go home
      if (isAuthenticated && state.matchedLocation == '/login') return '/';

      return null;
    },
    routes: [
      GoRoute(
        path: '/setup',
        builder: (context, state) => const SetupScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'add',
            builder: (context, state) => const AddEditScreen(),
          ),
          GoRoute(
            path: 'edit',
            builder: (context, state) {
              final entry = state.extra as PasswordEntry;
              return AddEditScreen(entry: entry);
            },
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});