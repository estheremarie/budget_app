// lib/utils/constants.dart
import 'package:flutter/material.dart';

class AppColors {
  // ✅ Couleurs SRB - Bleu foncé (comme le Sidebar)
  static const Color bluePrincipal = Color(0xFF0D1B2A);
  static const Color blueSecondaire = Color(0xFF1B2E4A);
  static const Color blueMoyen = Color(0xFF1A2A3A);
  static const Color blueFonce = Color(0xFF0F1E2F);
  static const Color blueClair = Color(0xFF2A4A6A);
  
  // ✅ Couleurs SRB - Or
  static const Color orPrincipal = Color(0xFFD4AF37);
  static const Color orClair = Color(0xFFF5D77B);
  static const Color orFonce = Color(0xFFC4942A);
  
  // ✅ Couleurs de base
  static const Color fond = Color(0xFFF5F7FA);
  static const Color blanc = Colors.white;
  static const Color noir = Color(0xFF1A1A1A);
  static const Color textePrincipal = Color(0xFF1A1A1A);
  static const Color texteSecondaire = Color(0xFF757575);
  static const Color texteTertiaire = Color(0xFFB0B0B0);
  
  // ✅ Compatibilité avec l'ancien code (vert remplacé par bleu)
  static const Color vertPrincipal = bluePrincipal;
  static const Color vertSecondaire = blueSecondaire;
  static const Color vertFonce = blueFonce;
  static const Color vertClair = blueClair;
  
  // ✅ Gradients
  static const Color gradientStart = bluePrincipal;
  static const Color gradientEnd = orPrincipal;
  
  // ✅ AJOUTER CES CONSTANTES (MANQUANTES)
  static const LinearGradient gradientOr = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orPrincipal, orFonce],
  );
  
  static const LinearGradient gradientBleuFonce = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bluePrincipal, blueSecondaire, blueMoyen],
  );
  
  static const LinearGradient gradientOrBleu = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orPrincipal, bluePrincipal],
  );
  
  static BoxShadow shadowOr = BoxShadow(
    color: orPrincipal.withOpacity(0.3),
    spreadRadius: 2,
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
  
  static BoxShadow shadowBleu = BoxShadow(
    color: bluePrincipal.withOpacity(0.2),
    spreadRadius: 2,
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
  
  // ✅ Compatibilité
  static const Color primary = bluePrincipal;
  static const Color primaryLight = blueClair;
  static const Color primaryDark = blueFonce;
  static const Color secondary = orPrincipal;
  static const Color secondaryLight = orClair;
  static const Color secondaryDark = orFonce;
  static const Color gold = orPrincipal;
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

// Le reste du fichier reste identique...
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
    color: AppColors.bluePrincipal,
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