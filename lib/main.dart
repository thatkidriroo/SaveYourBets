import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/bet_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => BetProvider()..loadBets(),
      child: const SaveYourBetsApp(),
    ),
  );
}

class SaveYourBetsApp extends StatelessWidget {
  const SaveYourBetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SaveYourBets',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}
