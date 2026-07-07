

class AppConstants {
  static const String appName = 'RupatVista';
  static const String appTagline = 'Discover the Beauty of Rupat Island';

  static String get baseUrl {
    // Gunakan IP yang sama dengan --host pada php artisan serve
    return 'http://192.168.1.6:8000/api'; 
  }

  static String get storageUrl {
    return 'http://192.168.1.6:8000/storage';
  }
}
