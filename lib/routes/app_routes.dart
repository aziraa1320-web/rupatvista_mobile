import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/destination/destinations_screen.dart';
import '../screens/destination/destination_detail_screen.dart';
import '../screens/event/event_detail_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../models/destination.dart';
import '../models/event.dart';

import '../screens/admin/admin_destination_form_screen.dart';
import '../screens/admin/admin_event_form_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String destinations = '/destinations';
  static const String destinationDetail = '/destination-detail';
  static const String eventDetail = '/event-detail';
  static const String adminDashboard = '/admin';
  static const String adminDestinationForm = '/admin-destination-form';
  static const String adminEventForm = '/admin-event-form';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());

      case home:
        return MaterialPageRoute(builder: (context) {
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          if (!authProvider.isLoggedIn) {
            // Redirect ke login jika tidak ada sesi aktif
            return const LoginScreen();
          }
          return const HomeScreen();
        });

      case destinations:
        return MaterialPageRoute(builder: (_) => const DestinationsScreen());

      case destinationDetail:
        final destination = settings.arguments as Destination;
        return MaterialPageRoute(
          builder: (_) => DestinationDetailScreen(destination: destination),
        );

      case eventDetail:
        final event = settings.arguments as Event;
        return MaterialPageRoute(
          builder: (_) => EventDetailScreen(event: event),
        );

      case adminDashboard:
        return MaterialPageRoute(builder: (context) {
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          if (!authProvider.isLoggedIn || !authProvider.isAdmin) {
            // Tampilkan halaman akses ditolak
            return Scaffold(
              backgroundColor: const Color(0xFFF5F0FF),
              appBar: AppBar(
                title: const Text('Akses Ditolak'),
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.security, size: 64, color: Colors.red.shade700),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Akses Ditolak',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade700,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Akses ditolak. Halaman khusus admin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade600, height: 1.5),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushReplacementNamed(
                            context,
                            authProvider.isLoggedIn ? AppRoutes.home : AppRoutes.login,
                          );
                        },
                        icon: const Icon(Icons.home),
                        label: Text(authProvider.isLoggedIn ? 'Kembali ke Home' : 'Login'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          return const AdminDashboardScreen();
        });

      case adminDestinationForm:
        final destination = settings.arguments as Destination?;
        return MaterialPageRoute(
          builder: (_) => AdminDestinationFormScreen(destination: destination),
        );

      case adminEventForm:
        final event = settings.arguments as Event?;
        return MaterialPageRoute(
          builder: (_) => AdminEventFormScreen(event: event),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Halaman tidak ditemukan: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
