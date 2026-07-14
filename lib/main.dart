import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/background_tasks.dart';
import 'services/notification_service.dart';
import 'services/ruso_repository.dart';
import 'services/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RusoRepository.instance.init();
  await NotificationService.instance.init();
  await initializeBackgroundTasks();

  final notificationsEnabled = await SettingsService.instance.getNotificationsEnabled();
  if (notificationsEnabled) {
    final minutes = await SettingsService.instance.getIntervalMinutes();
    await schedulePeriodicReview(Duration(minutes: minutes));
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ruso',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00BCD4),
          secondary: Color(0xFF1DE9B6),
          surface: Color(0xFF1E1E2E),
        ),
        scaffoldBackgroundColor: const Color(0xFF0D0D1A),
        cardTheme: CardThemeData(
          color: const Color(0xFF1A1A2E),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1A2E),
          elevation: 0,
          centerTitle: true,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF1A1A2E),
          indicatorColor: const Color(0xFF00BCD4).withValues(alpha: 0.3),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
