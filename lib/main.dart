import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'screens/kiosk_screen.dart';
import 'screens/settings_screen.dart';
import 'services/api_service.dart';
import 'services/database_service.dart';
import 'providers/service_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  await DatabaseService.instance.init();
  
  // Update API service base URL from local settings
  await ApiService.updateBaseUrl();
  
  // Set preferred orientations to landscape
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // Hide system UI for kiosk mode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  runApp(
    const ProviderScope(
      child: AntrianKioskApp(),
    ),
  );
}

class AntrianKioskApp extends ConsumerWidget {
  const AntrianKioskApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Antrian Kiosk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Inter',
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const KioskScreen(),
      routes: {
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}