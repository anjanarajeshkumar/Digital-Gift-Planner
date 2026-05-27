import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/data_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/onboarding/onboarding_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    debugPrint("Initializing Firebase...");
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint("Firebase Initialized");

    debugPrint("Loading Environment Variables...");
    await dotenv.load(fileName: ".env");
    debugPrint("Environment Variables Loaded (Step Complete)");

    debugPrint("Initializing Notifications (Async)...");
    // Do not await to avoid blocking startup if it hangs
    NotificationService()
        .init()
        .then((_) {
          debugPrint("Notifications Initialized (Success)");
        })
        .catchError((e) {
          debugPrint("Notification Initialization Failed: $e");
        });

    debugPrint("Loading Preferences...");
    final prefs = await SharedPreferences.getInstance();
    final bool seenOnboarding = prefs.getBool('seenOnboarding') ?? false;
    debugPrint("Preferences Loaded. Seen Onboarding: $seenOnboarding");

    runApp(DigitalGiftPlannerApp(seenOnboarding: seenOnboarding));
  } catch (e, stack) {
    debugPrint("Initialization Failed: $e");
    debugPrint(stack.toString());
    runApp(ErrorApp(error: e.toString()));
  }
}

class ErrorApp extends StatelessWidget {
  final String error;
  const ErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.red.shade50,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  "Startup Error",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  error,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DigitalGiftPlannerApp extends StatelessWidget {
  final bool seenOnboarding;
  const DigitalGiftPlannerApp({super.key, required this.seenOnboarding});

  @override
  Widget build(BuildContext context) {
    // Use Selector to ONLY rebuild MaterialApp when themeMode changes.
    // Previously, the entire app rebuilt on every notifyListeners() call.
    return Selector<DataProvider, String>(
      selector: (_, data) => data.themeMode,
      builder: (context, mode, _) {
        ThemeData theme = AppTheme.lightTheme;
        ThemeMode themeMode = ThemeMode.system;

        if (mode == 'light') {
          themeMode = ThemeMode.light;
        } else if (mode == 'dark') {
          themeMode = ThemeMode.dark;
        } else if (mode == 'festive') {
          themeMode = ThemeMode.light;
          theme = AppTheme.festiveTheme;
        } else if (mode == 'corporate') {
          themeMode = ThemeMode.light;
          theme = AppTheme.corporateTheme;
        }

        return MaterialApp(
          title: 'Digital Gift Planner',
          debugShowCheckedModeBanner: false,
          theme: theme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          home: seenOnboarding
              ? const AuthWrapper()
              : const OnboardingScreen(),
        );
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        debugPrint(
          "AuthWrapper: Building. isAuthenticated: ${auth.isAuthenticated}",
        );
        if (auth.isAuthenticated) {
          return const MainScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
