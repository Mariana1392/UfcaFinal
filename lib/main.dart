import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/associate_provider.dart';
import 'providers/dashboard_provider.dart';
import 'screens/credits_screen.dart';
import 'screens/savings_screen.dart';
import 'screens/referrals_screen.dart';
import 'screens/sales_screen.dart';


void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AssociateProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema Cooperativa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1976D2),
          brightness: Brightness.light,
        ),
        useMaterial3: true,

        /// 🔹 CORREGIDO: CardTheme -> CardThemeData
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1976D2), width: 2),
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: Consumer<AuthProvider>(
    builder: (context, auth, _) {
      return auth.isAuthenticated
          ? const HomeScreen()
          : const LoginScreen();
    },
  ),

  
  onGenerateRoute: (settings) {
    switch (settings.name) {
      case '/credits':
        return MaterialPageRoute(
          builder: (_) => const CreditsScreen(),
        );
      case '/savings':
        return MaterialPageRoute(
          builder: (_) => const SavingsScreen(),
        );
      case '/referrals':
        return MaterialPageRoute(
          builder: (_) => const ReferralsScreen(),
        );
      case '/sales':
        return MaterialPageRoute(
          builder: (_) => const SalesScreen(),
        );
      default:
        return null;
    }
  },
);
  }
}
