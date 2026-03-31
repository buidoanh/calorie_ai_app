import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/calorie_provider.dart';
import 'utils/app_theme.dart';
import 'views/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CalorieProvider()),
      ],
      child: const CalorieAIApp(),
    ),
  );
}

class CalorieAIApp extends StatelessWidget {
  const CalorieAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calorie AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: SplashScreen(),
    );
  }
}
