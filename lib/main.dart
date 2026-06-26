import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/luxury_theme.dart';
import 'state/portfolio_state.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set status bar colors to fit the light theme (dark icons on light background)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: LuxuryColors.primaryBg,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  
  // Force portrait orientation for standard mobile presentation
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    PortfolioProvider(
      notifier: PortfolioState(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinGlow',
      debugShowCheckedModeBanner: false,
      theme: LuxuryTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
