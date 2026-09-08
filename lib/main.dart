// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/auth_provider.dart';
import 'providers/compte_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/dashboard_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/reset_password_screen.dart';
import 'config/api_config.dart';

void main() async {
  // ✅ Initialiser Flutter
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ Initialiser les données de localisation pour intl
  await initializeDateFormatting('fr_FR', null);
  
  // ✅ Définir la locale par défaut
  Intl.defaultLocale = 'fr_FR';
  
  // ✅ Afficher la configuration API au démarrage (pour debug)
  ApiConfig.printConfig();
  
  // ✅ Tester la connexion au serveur
  final accessible = await ApiConfig.isServerAccessible();
  if (accessible) {
    print('✅ Serveur accessible !');
  } else {
    print('❌ ATTENTION : Serveur INACCESSIBLE !');
    print('🔍 Vérifiez que le backend est bien démarré');
    print('🔍 Vérifiez l\'IP et le port dans ApiConfig');
  }
  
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
          primaryColor: const Color(0xFF0D7C3F),
          fontFamily: 'Roboto',
          fontFamilyFallback: const ['sans-serif', 'sans-serif-light'],
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0D7C3F),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0D7C3F),
            primary: const Color(0xFF0D7C3F),
            secondary: const Color(0xFFD4AF37),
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
              borderSide: const BorderSide(
                color: Color(0xFFD4AF37),
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        initialRoute: '/login',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/login':
              return MaterialPageRoute(builder: (_) => const LoginScreen());
            case '/home':
              return MaterialPageRoute(builder: (_) => const HomeScreen());
            case '/reset-password':
              final token = settings.arguments as String? ?? '';
              return MaterialPageRoute(
                builder: (_) => ResetPasswordScreen(token: token),
              );
            default:
              return MaterialPageRoute(builder: (_) => const LoginScreen());
          }
        },
      ),
    );
  }
}