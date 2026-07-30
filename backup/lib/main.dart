// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';  // ✅ Ajouté pour les données locales
import 'providers/auth_provider.dart';
import 'providers/compte_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/dashboard_provider.dart';
import 'utils/constants.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/reset_password_screen.dart';

void main() async {
  // ✅ Initialiser Flutter
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ Initialiser les données de localisation pour intl
  await initializeDateFormatting('fr_FR', null);
  
  // ✅ Définir la locale par défaut
  Intl.defaultLocale = 'fr_FR';
  
  // ✅ Cacher la barre de statut
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  
  // ✅ Forcer l'orientation portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CompteProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: MaterialApp(
        title: 'SRB - Exécution Budgétaire',
        debugShowCheckedModeBanner: false,
        locale: const Locale('fr', 'FR'),
        theme: ThemeData(
          primaryColor: AppColors.vertPrincipal,
          fontFamily: 'Roboto',
          fontFamilyFallback: const ['sans-serif', 'sans-serif-light'],
          textTheme: const TextTheme(
            displayLarge: TextStyle(fontFamily: 'Roboto', fontSize: 24, fontWeight: FontWeight.bold),
            displayMedium: TextStyle(fontFamily: 'Roboto', fontSize: 20, fontWeight: FontWeight.bold),
            displaySmall: TextStyle(fontFamily: 'Roboto', fontSize: 18, fontWeight: FontWeight.w600),
            headlineMedium: TextStyle(fontFamily: 'Roboto', fontSize: 16, fontWeight: FontWeight.w600),
            headlineSmall: TextStyle(fontFamily: 'Roboto', fontSize: 14, fontWeight: FontWeight.w600),
            titleLarge: TextStyle(fontFamily: 'Roboto', fontSize: 16, fontWeight: FontWeight.w500),
            titleMedium: TextStyle(fontFamily: 'Roboto', fontSize: 14, fontWeight: FontWeight.w500),
            titleSmall: TextStyle(fontFamily: 'Roboto', fontSize: 12, fontWeight: FontWeight.w500),
            bodyLarge: TextStyle(fontFamily: 'Roboto', fontSize: 16),
            bodyMedium: TextStyle(fontFamily: 'Roboto', fontSize: 14),
            bodySmall: TextStyle(fontFamily: 'Roboto', fontSize: 12),
            labelLarge: TextStyle(fontFamily: 'Roboto', fontSize: 14, fontWeight: FontWeight.w600),
            labelMedium: TextStyle(fontFamily: 'Roboto', fontSize: 12, fontWeight: FontWeight.w500),
            labelSmall: TextStyle(fontFamily: 'Roboto', fontSize: 10, fontWeight: FontWeight.w500),
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.vertPrincipal,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.vertPrincipal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.vertPrincipal,
            primary: AppColors.vertPrincipal,
            secondary: AppColors.vertSecondaire,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.vertPrincipal,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
          '/reset-password': (context) => ResetPasswordScreen(
            token: ModalRoute.of(context)?.settings.arguments as String? ?? '',
          ),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/reset-password') {
            final token = settings.arguments as String? ?? '';
            return MaterialPageRoute(
              builder: (context) => ResetPasswordScreen(token: token),
            );
          }
          return null;
        },
      ),
    );
  }
}