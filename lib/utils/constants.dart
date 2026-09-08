// lib/utils/constants.dart
import 'package:flutter/material.dart';

// ============================================================
// COULEURS - VERT PROFESSIONNEL
// ============================================================
class AppColors {
  // ✅ Couleurs principales - Vert
  static const Color vertPrincipal = Color(0xFF0D7C3F);   // Vert foncé professionnel
  static const Color vertClair = Color(0xFF10B981);       // Vert émeraude
  static const Color vertFonce = Color(0xFF065F32);       // Vert très foncé
  static const Color vertMoyen = Color(0xFF059669);       // Vert moyen
  static const Color vertTresClair = Color(0xFFD1FAE5);   // Vert très clair
  static const Color vertPale = Color(0xFFECFDF5);        // Vert pâle (fond)
  
  // ✅ Couleurs dorées (pour les accents)
  static const Color orPrincipal = Color(0xFFD4AF37);
  static const Color orClair = Color(0xFFF5D77B);
  static const Color orFonce = Color(0xFFC4942A);
  
  // ✅ Couleurs de base
  static const Color fond = Color(0xFFF8FAFC);
  static const Color blanc = Colors.white;
  static const Color noir = Color(0xFF1A1A1A);
  static const Color textePrincipal = Color(0xFF1A1A1A);
  static const Color texteSecondaire = Color(0xFF64748B);
  static const Color texteTertiaire = Color(0xFFB0B0B0);
  
  // ✅ Gradients
  static const LinearGradient gradientVert = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [vertPrincipal, vertClair],
  );
  
  static const LinearGradient gradientVertFonce = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [vertFonce, vertPrincipal],
  );
  
  static const LinearGradient gradientVertClair = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [vertClair, Color(0xFF34D399)],
  );
  
  static const LinearGradient gradientOr = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orPrincipal, orFonce],
  );
  
  // ✅ Ombres
  static BoxShadow shadowVert = BoxShadow(
    color: vertPrincipal.withOpacity(0.3),
    spreadRadius: 2,
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
  
  static BoxShadow shadowOr = BoxShadow(
    color: orPrincipal.withOpacity(0.3),
    spreadRadius: 2,
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
  
  static BoxShadow shadowLight = BoxShadow(
    color: Colors.black.withOpacity(0.05),
    spreadRadius: 1,
    blurRadius: 8,
    offset: const Offset(0, 2),
  );
  
  static BoxShadow shadowMedium = BoxShadow(
    color: Colors.black.withOpacity(0.1),
    spreadRadius: 2,
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
  
  static BoxShadow shadowHeavy = BoxShadow(
    color: Colors.black.withOpacity(0.15),
    spreadRadius: 4,
    blurRadius: 20,
    offset: const Offset(0, 8),
  );
  
  // ✅ Système
  static const Color primary = vertPrincipal;
  static const Color primaryLight = vertClair;
  static const Color primaryDark = vertFonce;
  static const Color secondary = orPrincipal;
  static const Color secondaryLight = orClair;
  static const Color secondaryDark = orFonce;
  static const Color gold = orPrincipal;
  static const Color background = fond;
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  static const Color surface = blanc;
  static const Color card = blanc;
  static const Color textPrimary = textePrincipal;
  static const Color textSecondary = texteSecondaire;
  static const Color textTertiary = texteTertiaire;
  static const Color border = Color(0xFFE2E8F0);
  
  // ✅ Pour la compatibilité avec le thème
  static const Color primaryColor = vertPrincipal;
  static const Color accentColor = orPrincipal;
  static const Color backgroundColor = fond;
  static const Color scaffoldBackgroundColor = fond;
  static const Color appBarColor = vertPrincipal;
  static const Color bottomNavigationBarColor = vertPrincipal;
  static const Color dividerColor = border;
  
  // ✅ Utilitaires
  static const Color transparent = Colors.transparent;
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  
  // ✅ Couleurs des rôles
  static const Color roleAdmin = error;
  static const Color roleComptable = success;
  static const Color roleChefBAF = warning;
  static const Color roleChefSRB = info;
  
  // ✅ Couleurs des statuts
  static const Color statusEnAttente = warning;
  static const Color statusApprouve = success;
  static const Color statusRefuse = error;
  static const Color statusTermine = Colors.grey;
  
  // ✅ Couleurs des taux
  static const Color tauxFaible = success;
  static const Color tauxMoyen = warning;
  static const Color tauxEleve = error;
  static const Color tauxCritique = Color(0xFFB71C1C);
}

// ============================================================
// ESPACEMENTS
// ============================================================
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
  
  // ✅ Padding standard
  static const EdgeInsets paddingXS = EdgeInsets.all(xs);
  static const EdgeInsets paddingSM = EdgeInsets.all(sm);
  static const EdgeInsets paddingMD = EdgeInsets.all(md);
  static const EdgeInsets paddingLG = EdgeInsets.all(lg);
  static const EdgeInsets paddingXL = EdgeInsets.all(xl);
  
  // ✅ Padding horizontal
  static const EdgeInsets paddingHorizontalSM = EdgeInsets.symmetric(horizontal: sm);
  static const EdgeInsets paddingHorizontalMD = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets paddingHorizontalLG = EdgeInsets.symmetric(horizontal: lg);
  
  // ✅ Padding vertical
  static const EdgeInsets paddingVerticalSM = EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets paddingVerticalMD = EdgeInsets.symmetric(vertical: md);
  static const EdgeInsets paddingVerticalLG = EdgeInsets.symmetric(vertical: lg);
  
  // ✅ Gap (espacement entre widgets)
  static const SizedBox gapXS = SizedBox(height: xs, width: xs);
  static const SizedBox gapSM = SizedBox(height: sm, width: sm);
  static const SizedBox gapMD = SizedBox(height: md, width: md);
  static const SizedBox gapLG = SizedBox(height: lg, width: lg);
  static const SizedBox gapXL = SizedBox(height: xl, width: xl);
}

// ============================================================
// TYPOGRAPHIE
// ============================================================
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
  
  static const TextStyle headline4 = TextStyle(
    fontSize: 16,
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
  
  static const TextStyle body3 = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.normal,
    color: AppColors.texteTertiaire,
  );
  
  static const TextStyle button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.5,
  );
  
  static const TextStyle buttonOr = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.vertPrincipal,
    letterSpacing: 0.5,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.texteSecondaire,
    letterSpacing: 0.5,
  );
  
  static const TextStyle captionBold = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppColors.textePrincipal,
    letterSpacing: 0.5,
  );
  
  static const TextStyle footerText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.5,
  );
  
  static const TextStyle smallText = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.texteSecondaire,
  );
  
  static const TextStyle smallTextBold = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textePrincipal,
  );
  
  static const TextStyle errorText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.error,
  );
  
  static const TextStyle successText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.success,
  );
  
  static const TextStyle warningText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.warning,
  );
  
  static const TextStyle infoText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.info,
  );
  
  // ✅ Styles de titre avec couleur or
  static TextStyle titleGold = titlePrincipal.copyWith(
    color: AppColors.orPrincipal,
  );
  
  static TextStyle titleVert = titlePrincipal.copyWith(
    color: AppColors.vertPrincipal,
  );
}

// ============================================================
// BORDURES ET FORMES
// ============================================================
class AppBorderRadius {
  static BorderRadius xs = BorderRadius.circular(4);
  static BorderRadius sm = BorderRadius.circular(8);
  static BorderRadius md = BorderRadius.circular(12);
  static BorderRadius lg = BorderRadius.circular(16);
  static BorderRadius xl = BorderRadius.circular(24);
  static BorderRadius xxl = BorderRadius.circular(32);
  static BorderRadius full = BorderRadius.circular(9999);
  
  static BorderRadius onlyTopLG = const BorderRadius.only(
    topLeft: Radius.circular(16),
    topRight: Radius.circular(16),
  );
  
  static BorderRadius onlyBottomLG = const BorderRadius.only(
    bottomLeft: Radius.circular(16),
    bottomRight: Radius.circular(16),
  );
}

// ============================================================
// DURÉES D'ANIMATION
// ============================================================
class AppDuration {
  static const Duration fastest = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration slower = Duration(milliseconds: 800);
  static const Duration slowest = Duration(milliseconds: 1200);
}

// ============================================================
// CLIPPER (pour le dessin personnalisé)
// ============================================================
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

// ============================================================
// CONSTANTES GÉNÉRALES
// ============================================================
class AppConstants {
  // ✅ Textes
  static const String appName = 'SRB - Exécution Budgétaire';
  static const String appVersion = '1.0.0';
  static const String appYear = '2026';
  
  // ✅ URLs
  static const String website = 'https://www.srb-budget.mg';
  static const String emailContact = 'contact@srb-budget.mg';
  
  // ✅ Limites
  static const int maxRetryAttempts = 3;
  static const int maxTransactionsPerPage = 50;
  static const int maxComptesPerPage = 100;
  static const int passwordMinLength = 6;
  static const int recoveryCodeLength = 6;
  
  // ✅ Dates
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String apiDateFormat = 'yyyy-MM-dd';
  
  // ✅ Messages
  static const String errorConnection = 'Impossible de se connecter au serveur';
  static const String errorTimeout = 'Délai d\'attente dépassé';
  static const String errorAuth = 'Session expirée, veuillez vous reconnecter';
  static const String errorDefault = 'Une erreur est survenue';
  static const String successDefault = 'Opération réussie';
  
  // ✅ Rôles
  static const List<String> roles = [
    'Administrateur',
    'Comptable',
    'Chef BAF',
    'Chef SRB',
  ];
  
  // ✅ Statistuts
  static const List<String> statutsTransaction = [
    'en_attente',
    'approuve',
    'refuse',
  ];
  
  // ✅ Périodes
  static const List<String> periodes = [
    'Mensuel',
    'Trimestriel',
    'Annuel',
  ];
  
  // ✅ Mois
  static const List<String> mois = [
    'Janvier',
    'Février',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Août',
    'Septembre',
    'Octobre',
    'Novembre',
    'Décembre',
  ];
}