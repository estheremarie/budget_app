// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';  // ✅ AJOUTÉ
import 'providers/auth_provider.dart';
import 'providers/compte_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/dashboard_provider.dart';
import 'utils/constants.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/reset_password_screen.dart';

void main() {
  // ✅ PLEIN ÉCRAN SUR ANDROID
  WidgetsFlutterBinding.ensureInitialized();
  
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
        theme: ThemeData(
          primaryColor: AppColors.vertPrincipal,
          fontFamily: 'Roboto',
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
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const LoginScreen(),
          '/home': (context) => HomeScreen(),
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