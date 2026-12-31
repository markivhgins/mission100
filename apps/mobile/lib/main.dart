import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
// Removed dart:html import to fix Android build
import 'package:shared_preferences/shared_preferences.dart';
import 'core/router.dart';
import 'features/auth/providers/auth_provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization failed (non-fatal): $e');
  }

  // Clear any stale mock tokens from previous dev sessions
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('accessToken');
  if (token == 'mock-jwt-token' || token == null) {
    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
  }

  runApp(const ProviderScope(child: Mission100App()));
}

class Mission100App extends ConsumerStatefulWidget {
  const Mission100App({super.key});

  @override
  ConsumerState<Mission100App> createState() => _Mission100AppState();
}

class _Mission100AppState extends ConsumerState<Mission100App> {
  @override
  void initState() {
    super.initState();
    _requestPermissions();
    Future.microtask(() {
      ref.read(authProvider.notifier).hydrate();
    });
  }

  Future<void> _requestPermissions() async {
    // Request location, activity recognition (step sensor), and notification permissions on mobile
    try {
      if (!kIsWeb) {
        await [
          Permission.locationWhenInUse,
          Permission.activityRecognition,
          Permission.notification,
        ].request();
      }
    } catch (e) {
      debugPrint('Error requesting startup permissions: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Mission100 Hospital',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          primary: const Color(0xFF10B981),
          secondary: const Color(0xFF059669),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1E293B),
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
