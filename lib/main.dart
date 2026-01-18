import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:rozcare/firebase_options.dart';
import 'theme.dart';
import 'nav.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'providers/auth_provider.dart';
import 'providers/group_provider.dart';
import 'providers/routine_provider.dart';
import 'providers/summary_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase only when appropriate. On web, skip if not configured.
  try {
    if (!kIsWeb) {
      await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform);
    } else {
      debugPrint(
          'Skipping Firebase init on web: no backend connected. Setup Firebase for web.');
    }
  } catch (e) {
    debugPrint('Firebase init skipped/failed: $e');
  }

  // Initialize Services
  final authService = AuthService();
  final firestoreService = FirestoreService();
  final storageService = StorageService();
  final notificationService = NotificationService();

  // Initialize Notifications
  try {
    await notificationService.init();
  } catch (e) {
    debugPrint("Notification init failed: $e");
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService, firestoreService),
        ),
        ChangeNotifierProvider(
          create: (_) => GroupProvider(firestoreService),
        ),
        ChangeNotifierProvider(
          create: (_) => RoutineProvider(
              firestoreService, storageService, notificationService),
        ),
        ChangeNotifierProvider(
          create: (_) => SummaryProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return MaterialApp.router(
      title: 'RozCare',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: AppRouter.router(authProvider),
    );
  }
}
