import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/landing_screen.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/home_screen.dart';
import '../screens/add_medicine_screen.dart';
import '../screens/record_health_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/breathing_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router(BuildContext context) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      redirect: (context, state) {
        try {
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          final isLoggedIn = authProvider.isLoggedIn;
          final isOnAuthPage = state.matchedLocation == '/login' || 
                               state.matchedLocation == '/signup' || 
                               state.matchedLocation == '/';
          
          if (isLoggedIn && isOnAuthPage) {
            return '/home';
          }
          
          return null;
        } catch (e) {
          return null;
        }
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const LandingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/add-medicine',
          builder: (context, state) => const AddMedicineScreen(),
        ),
        GoRoute(
          path: '/record-health',
          builder: (context, state) => const RecordHealthScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/breathing',
          builder: (context, state) => const BreathingScreen(),
        ),
      ],
    );
  }
}
