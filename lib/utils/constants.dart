import 'package:flutter/material.dart';

class AppColors {
  // ✅ Couleurs SRB - Vert
  static const Color vertPrincipal = Color(0xFF0B6E4F);
  static const Color vertSecondaire = Color(0xFF1B9C68);
  static const Color vertClair = Color(0xFF2ECC71);
  static const Color vertFonce = Color(0xFF065A42);
  
  // ✅ Couleurs SRB - Or
  static const Color orPrincipal = Color.fromARGB(255, 243, 168, 7);
  static const Color orClair = Color.fromARGB(255, 241, 186, 4);
  static const Color orFonce = Color.fromARGB(255, 245, 177, 6);
  
  // ✅ Couleurs de base
  static const Color fond = Color(0xFFF5F7FA);
  static const Color blanc = Colors.white;
  static const Color noir = Color(0xFF1A1A1A);
  static const Color textePrincipal = Color(0xFF1A1A1A);
  static const Color texteSecondaire = Color(0xFF757575);
  static const Color texteTertiaire = Color(0xFFB0B0B0);
  
  // ✅ Gradients
  static const Color gradientStart = vertPrincipal;
  static const Color gradientEnd = orPrincipal;
  
  // ✅ Compatibilité
  static const Color primary = vertPrincipal;
  static const Color primaryLight = vertSecondaire;
  static const Color primaryDark = vertFonce;
  static const Color secondary = orPrincipal;
  static const Color secondaryLight = orClair;
  static const Color secondaryDark = orFonce;
  static const Color gold = orClair;
  static const Color background = fond;
  static const Color success = Color(0xFF43A047);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFC107);
  static const Color surface = blanc;
  static const Color card = blanc;
  static const Color textPrimary = textePrincipal;
  static const Color textSecondary = texteSecondaire;
  static const Color textTertiary = texteTertiaire;
  static const Color border = Color(0xFFE5E7EB);
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppTextStyle {
  static const TextStyle titlePrincipal = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: 1,
    color: AppColors.vertPrincipal,
  );
  
  static const TextStyle titleSecondaire = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.orPrincipal,
  );
  
  static const TextStyle headline1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textePrincipal,
  );
  
  static const TextStyle headline2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textePrincipal,
  );
  
  static const TextStyle headline3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textePrincipal,
  );
  
  static const TextStyle body1 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.texteSecondaire,
  );
  
  static const TextStyle body2 = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.texteSecondaire,
  );
  
  static const TextStyle button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.5,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.texteSecondaire,
    letterSpacing: 0.5,
  );
  
  static const TextStyle footerText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.5,
  );
}

// ✅ ClipPath pour le haut de la carte
class TopCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    
    path.lineTo(0, 0);
    path.lineTo(0, size.height);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.3,
      size.width,
      size.height,
    );
    path.lineTo(size.width, 0);
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}