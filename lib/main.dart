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
        // Paleta suave tipo "Tokyo Night": oscura pero sin negros ni acentos
        // neón puros, para que sea más cómoda a la vista.
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7DCFB6),
          secondary: Color(0xFFE0AF68),
          surface: Color(0xFF24283B),
        ),
        scaffoldBackgroundColor: const Color(0xFF1A1B26),
        cardTheme: CardThemeData(
          color: const Color(0xFF24283B),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1F2335),
          elevation: 0,
          centerTitle: true,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF1F2335),
          indicatorColor: const Color(0xFF7DCFB6).withValues(alpha: 0.25),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7DCFB6),
            foregroundColor: const Color(0xFF1A1B26),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF7DCFB6),
            foregroundColor: const Color(0xFF1A1B26),
          ),
        ),
        textTheme: ThemeData.dark().textTheme.apply(
              bodyColor: const Color(0xFFC0CAF5),
              displayColor: const Color(0xFFC0CAF5),
            ),
      ),
      home: const HomeScreen(),
    );
  }
}
