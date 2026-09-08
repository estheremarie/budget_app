// lib/widgets/sidebar.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/compte_provider.dart';
import '../providers/transaction_provider.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/comptes_screen.dart';
import '../screens/transactions_screen.dart';
import '../screens/performance_analyse_screen.dart';
import '../utils/responsive_utils.dart';

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTap;

  // ✅ COULEURS SIDEBAR
  static const Color sidebarBg = Color(0xFF12324A);
  static const Color textColor = Color(0xFFFFFFFF);
  static const Color iconColor = Color(0xFFDDE5EC);
  static const Color activeColor = Color(0xFF1976D2);
  static const Color separatorColor = Color(0xFF31556B);
  static const Color logoutBg = Color(0xFFFEE2E2);
  static const Color logoutText = Color(0xFFE5484D);
  static const Color logoutIcon = Color(0xFFE5484D);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color goldColor = Color(0xFFD4A843);
  static const Color successColor = Color(0xFF0F766E);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color dangerColor = Color(0xFFEF4444);
  static const Color headerBg = Color(0xFF12324A);
  static const Color primaryText = Color(0xFF17324D);
  static const Color secondaryText = Color(0xFF6B7280);
  static const Color primaryTextLight = Color(0xFF1A2A3A);
  static const Color cardBgAlt = Color(0xFFF7F9FC);
  static const Color cardBorder = Color(0xFFDDE5EC);

  // ✅ COULEURS SUPPLEMENTAIRES
  static const Color blueColor = Color(0xFF1976D2);
  static const Color turquoiseColor = Color(0xFF12877D);
  static const Color orangeColor = Color(0xFFF2A900);
  static const Color purpleColor = Color(0xFF7C4DCC);
  static const Color greenColor = Color(0xFF159A6C);

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final isSmallScreen = ResponsiveUtils.isSmallScreen(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    if (isDesktop) {
      return Container(
        width: 260,
        color: sidebarBg,
        child: _buildSidebarContent(context, user, isSmallScreen, isDesktop: true),
      );
    }

    return Drawer(
      width: isSmallScreen ? 280 : 320,
      backgroundColor: sidebarBg,
      child: _buildSidebarContent(context, user, isSmallScreen, isDesktop: false),
    );
  }

  Widget _buildSidebarContent(
    BuildContext context,
    dynamic user,
    bool isSmallScreen, {
    required bool isDesktop,
  }) {
    return Container(
      color: sidebarBg,
      child: Column(
        children: [
          // ✅ HEADER
          _buildHeader(context, user, isSmallScreen, isDesktop),
          
          // ✅ MENU ITEMS
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                vertical: isSmallScreen ? 8 : 12,
                horizontal: 12,
              ),
              children: [
                _buildMenuItem(
                  icon: Icons.dashboard_outlined,
                  selectedIcon: Icons.dashboard,
                  title: 'Accueil',
                  index: 0,
                  context: context,
                  isSmallScreen: isSmallScreen,
                ),
                _buildMenuItem(
                  icon: Icons.account_balance_wallet_outlined,
                  selectedIcon: Icons.account_balance_wallet,
                  title: 'Comptes',
                  index: 1,
                  context: context,
                  isSmallScreen: isSmallScreen,
                ),
                _buildMenuItem(
                  icon: Icons.swap_horiz_outlined,
                  selectedIcon: Icons.swap_horiz,
                  title: 'Opérations',
                  index: 2,
                  context: context,
                  isSmallScreen: isSmallScreen,
                ),
                _buildMenuItem(
                  icon: Icons.analytics_outlined,
                  selectedIcon: Icons.analytics,
                  title: 'Analyse',
                  index: 3,
                  context: context,
                  isSmallScreen: isSmallScreen,
                ),
                
                // ✅ SEPARATEUR
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  color: separatorColor,
                ),
                
                // ✅ BOUTON ASSISTANTS IA
                _buildAssistantButton(context, isSmallScreen),
                
                const SizedBox(height: 8),
                
                // ✅ SEPARATEUR
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  color: separatorColor,
                ),
                
                const SizedBox(height: 8),
                
                // ✅ Profil utilisateur
                _buildUserProfile(context, user, isSmallScreen),
                
                const SizedBox(height: 10),
                
                // ✅ Déconnexion
                _buildLogoutButton(context, isSmallScreen),
                
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================
  Widget _buildHeader(
    BuildContext context,
    dynamic user,
    bool isSmallScreen,
    bool isDesktop,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: isSmallScreen ? 16 : 20,
        horizontal: 16,
      ),
      decoration: const BoxDecoration(
        color: sidebarBg,
        border: Border(
          bottom: BorderSide(
            color: separatorColor,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // ✅ Logo sans background
          Container(
            width: isSmallScreen ? 64 : 72,
            height: isSmallScreen ? 64 : 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: goldColor,
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/SRB.jpg',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(
                      Icons.account_balance,
                      size: isSmallScreen ? 32 : 40,
                      color: goldColor,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          // ✅ Titre
          Column(
            children: [
              Text(
                'SERVICE REGIONAL',
                style: TextStyle(
                  fontSize: isSmallScreen ? 13 : 15,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                'DU BUDGET',
                style: TextStyle(
                  fontSize: isSmallScreen ? 13 : 15,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          const SizedBox(height: 6),
          // ✅ Sous-titre
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: whiteColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              "Système d'Exécution Budgétaire",
              style: TextStyle(
                fontSize: isSmallScreen ? 9 : 11,
                fontWeight: FontWeight.w500,
                color: textColor.withOpacity(0.8),
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          // ✅ Ligne décorative
          Container(
            height: 2,
            width: 32,
            decoration: BoxDecoration(
              color: goldColor,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          if (!isDesktop) ...[
            const SizedBox(height: 8),
            // ✅ Bouton fermer pour mobile
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: whiteColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.close,
                  color: textColor.withOpacity(0.6),
                  size: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // MENU ITEM
  // ============================================================
  Widget _buildMenuItem({
    required IconData icon,
    required IconData selectedIcon,
    required String title,
    required int index,
    required BuildContext context,
    required bool isSmallScreen,
  }) {
    final isSelected = selectedIndex == index;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      height: isSmallScreen ? 44 : 48,
      decoration: BoxDecoration(
        color: isSelected ? activeColor : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: activeColor.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () {
              onItemTap(index);
              if (!ResponsiveUtils.isDesktop(context)) {
                Navigator.pop(context);
              }
            },
            borderRadius: BorderRadius.circular(8),
            hoverColor: whiteColor.withOpacity(0.08),
            splashColor: whiteColor.withOpacity(0.15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    isSelected ? selectedIcon : icon,
                    color: isSelected ? textColor : iconColor,
                    size: isSmallScreen ? 20 : 22,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: isSelected ? textColor : iconColor,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: isSmallScreen ? 14 : 15,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Container(
                      width: 3,
                      height: 20,
                      decoration: BoxDecoration(
                        color: whiteColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ASSISTANT BUTTON - AMÉLIORÉ AVEC SUGGESTIONS
  // ============================================================
  Widget _buildAssistantButton(BuildContext context, bool isSmallScreen) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: activeColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: activeColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () {
              if (!ResponsiveUtils.isDesktop(context)) {
                Navigator.pop(context);
              }
              _showAssistantDialog(context);
            },
            borderRadius: BorderRadius.circular(8),
            hoverColor: whiteColor.withOpacity(0.08),
            splashColor: whiteColor.withOpacity(0.15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.smart_toy,
                      color: activeColor,
                      size: isSmallScreen ? 18 : 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Assistants IA',
                      style: TextStyle(
                        color: activeColor,
                        fontWeight: FontWeight.w600,
                        fontSize: isSmallScreen ? 14 : 15,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: activeColor.withOpacity(0.4),
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // USER PROFILE
  // ============================================================
  Widget _buildUserProfile(BuildContext context, dynamic user, bool isSmallScreen) {
    final displayName = user?.displayName ?? user?.nom ?? 'Utilisateur';
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: whiteColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: whiteColor.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: isSmallScreen ? 18 : 20,
            backgroundColor: activeColor,
            child: Text(
              initial,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: isSmallScreen ? 14 : 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: isSmallScreen ? 13 : 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: successColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'En ligne',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 10 : 11,
                        color: successColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: user?.role == 'admin' 
                            ? activeColor.withOpacity(0.15) 
                            : successColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        user?.role ?? 'user',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 8 : 9,
                          fontWeight: FontWeight.w600,
                          color: user?.role == 'admin' ? activeColor : successColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOGOUT BUTTON
  // ============================================================
  Widget _buildLogoutButton(BuildContext context, bool isSmallScreen) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: isSmallScreen ? 44 : 48,
      decoration: BoxDecoration(
        color: logoutBg.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: logoutText.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () => _showLogoutDialog(context),
            borderRadius: BorderRadius.circular(8),
            hoverColor: logoutText.withOpacity(0.08),
            splashColor: logoutText.withOpacity(0.15),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.logout,
                    color: logoutIcon,
                    size: isSmallScreen ? 20 : 22,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Déconnexion',
                      style: TextStyle(
                        color: logoutText,
                        fontSize: isSmallScreen ? 14 : 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: logoutText.withOpacity(0.4),
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // DIALOGUE LOGOUT
  // ============================================================
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: const Color(0xFF1A2A3A),
          title: Row(
            children: [
              Icon(Icons.logout, color: logoutText, size: 28),
              const SizedBox(width: 12),
              Text(
                'Déconnexion',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          content: Text(
            'Êtes-vous sûr de vouloir vous déconnecter ?',
            style: TextStyle(
              fontSize: 16,
              color: textColor.withOpacity(0.7),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Annuler',
                style: TextStyle(
                  color: textColor.withOpacity(0.7),
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final authProvider = context.read<AuthProvider>();
                await authProvider.logout();
                
                if (context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: logoutText,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: const Text('Déconnecter', style: TextStyle(fontSize: 15)),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // DIALOGUE ASSISTANT IA - AMÉLIORÉ AVEC SUGGESTIONS
  // ============================================================
  void _showAssistantDialog(BuildContext context) {
    final isSmallScreen = ResponsiveUtils.isSmallScreen(context);
    final user = context.read<AuthProvider>().user;
    final prenom = user?.displayName ?? user?.nom ?? 'Utilisateur';
    final dashboardProvider = context.read<DashboardProvider>();
    final compteProvider = context.read<CompteProvider>();
    final transactionProvider = context.read<TransactionProvider>();

    // ✅ Récupération des données pour les suggestions
    final comptes = compteProvider.comptes;
    final engagements = transactionProvider.engagements;
    final liquidations = transactionProvider.liquidations;

    // ✅ Calcul du compte le plus actif
    Map<String, double> activiteParCompte = {};
    for (var eng in engagements) {
      final compte = eng['compte']?.toString() ?? 'N/A';
      activiteParCompte[compte] = (activiteParCompte[compte] ?? 0) + _toDouble(eng['montant']);
    }
    for (var liq in liquidations) {
      final compte = liq['compte']?.toString() ?? 'N/A';
      activiteParCompte[compte] = (activiteParCompte[compte] ?? 0) + _toDouble(liq['montant']);
    }

    String compteActif = 'Aucun compte actif';
    double maxActivite = 0.0;
    activiteParCompte.forEach((compte, montant) {
      if (montant > maxActivite) {
        maxActivite = montant;
        compteActif = compte;
      }
    });

    // ✅ Opérations en attente
    final operationsEnAttente = engagements.where((e) => e['statut'] == 'en_attente').length +
        liquidations.where((l) => l['statut'] == 'en_attente').length;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.smart_toy, color: activeColor, size: 28),
              const SizedBox(width: 12),
              Text(
                'Assistants IA',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ Message de bienvenue
                Text(
                  'Bonjour $prenom ! 👋',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Je suis votre assistant IA pour la gestion budgétaire. Voici quelques suggestions pour vous aider :',
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: 16),
                
                // ✅ SUGGESTIONS RAPIDES
                Text(
                  '💡 Suggestions rapides',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                
                // ✅ Carte Suggestion 1 - Analyser mon budget
                _buildSuggestionCard(
                  icon: Icons.analytics_outlined,
                  title: 'Analyser mon budget',
                  subtitle: 'Voir une analyse complète de votre budget',
                  color: blueColor,
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToAnalysis(context);
                  },
                ),
                const SizedBox(height: 8),
                
                // ✅ Carte Suggestion 2 - Compte le plus actif
                _buildSuggestionCard(
                  icon: Icons.account_balance,
                  title: 'Compte le plus actif',
                  subtitle: compteActif != 'Aucun compte actif' 
                      ? 'Le compte $compteActif est le plus utilisé avec ${_formatAmount(maxActivite)}' 
                      : 'Aucune activité détectée',
                  color: turquoiseColor,
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToComptes(context);
                  },
                ),
                const SizedBox(height: 8),
                
                // ✅ Carte Suggestion 3 - Résumé budgétaire
                _buildSuggestionCard(
                  icon: Icons.summarize_outlined,
                  title: 'Générer un résumé budgétaire',
                  subtitle: 'Taux d\'exécution : ${dashboardProvider.tauxExecution.toStringAsFixed(1)}%',
                  color: purpleColor,
                  onTap: () {
                    Navigator.pop(context);
                    _showBudgetSummary(context);
                  },
                ),
                const SizedBox(height: 8),
                
                // ✅ Carte Suggestion 4 - Opérations en attente
                _buildSuggestionCard(
                  icon: Icons.pending_actions_outlined,
                  title: 'Opérations en attente',
                  subtitle: operationsEnAttente > 0 
                      ? '$operationsEnAttente opération(s) en attente de validation' 
                      : 'Aucune opération en attente',
                  color: warningColor,
                  onTap: () {
                    Navigator.pop(context);
                    _navigateToTransactions(context);
                  },
                ),
                const SizedBox(height: 16),
                
                // ✅ RÉSUMÉ BUDGÉTAIRE
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardBgAlt,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: cardBorder, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.insights,
                            color: activeColor,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '📊 Résumé budgétaire',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow('💰 Crédit initial', _formatAmount(dashboardProvider.creditInitial)),
                      _buildInfoRow('💳 Crédit actuel', _formatAmount(dashboardProvider.creditActuel)),
                      _buildInfoRow('📈 Taux d\'exécution', '${dashboardProvider.tauxExecution.toStringAsFixed(1)}%'),
                      _buildInfoRow('📊 Nombre de comptes', '${comptes.length}'),
                      _buildInfoRow('📋 Engagements', '${engagements.length}'),
                      _buildInfoRow('✅ Liquidations', '${liquidations.length}'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                // ✅ Texte d'aide
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: warningColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: warningColor.withOpacity(0.15),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: warningColor,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Cliquez sur une suggestion pour obtenir plus d\'informations ou naviguer directement.',
                          style: TextStyle(
                            fontSize: 12,
                            color: secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor: primaryText.withOpacity(0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              ),
              child: Text(
                'Fermer',
                style: TextStyle(
                  color: primaryText,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // CARTE DE SUGGESTION
  // ============================================================
  Widget _buildSuggestionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: color.withOpacity(0.15),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: secondaryText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color.withOpacity(0.4),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // NAVIGATION - Navigation vers les différents écrans
  // ============================================================
  void _navigateToAnalysis(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PerformanceAnalyseScreen()),
    );
  }

  void _navigateToComptes(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ComptesScreen()),
    );
  }

  void _navigateToTransactions(BuildContext context) {
    // ✅ Correction : utiliser TransactionsScreen sans préfixe
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const TransactionsScreen()),
    );
  }

  void _showBudgetSummary(BuildContext context) {
    final dashboardProvider = context.read<DashboardProvider>();
    final compteProvider = context.read<CompteProvider>();
    final transactionProvider = context.read<TransactionProvider>();

    final comptes = compteProvider.comptes;
    final engagements = transactionProvider.engagements;
    final liquidations = transactionProvider.liquidations;

    double totalEngagements = 0.0;
    for (var eng in engagements) {
      totalEngagements += _toDouble(eng['montant']);
    }
    double totalLiquidations = 0.0;
    for (var liq in liquidations) {
      totalLiquidations += _toDouble(liq['montant']);
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Icon(Icons.summarize, color: purpleColor, size: 28),
            const SizedBox(width: 12),
            Text(
              'Résumé budgétaire',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryInfoRow('💰 Crédit initial', _formatAmount(dashboardProvider.creditInitial), blueColor),
              _buildSummaryInfoRow('💳 Crédit actuel', _formatAmount(dashboardProvider.creditActuel), turquoiseColor),
              _buildSummaryInfoRow('📊 Engagements', _formatAmount(totalEngagements), orangeColor),
              _buildSummaryInfoRow('✅ Liquidations', _formatAmount(totalLiquidations), purpleColor),
              _buildSummaryInfoRow('📈 Taux d\'exécution', '${dashboardProvider.tauxExecution.toStringAsFixed(1)}%', 
                  dashboardProvider.tauxExecution >= 70 ? successColor : warningColor),
              _buildSummaryInfoRow('🏦 Nombre de comptes', '${comptes.length}', activeColor),
              _buildSummaryInfoRow('📋 Engagements', '${engagements.length}', orangeColor),
              _buildSummaryInfoRow('✅ Liquidations', '${liquidations.length}', purpleColor),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              backgroundColor: primaryText.withOpacity(0.05),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
            child: Text(
              'Fermer',
              style: TextStyle(
                color: primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryInfoRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: secondaryText,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: primaryText.withOpacity(0.6),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: activeColor,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FORMAT AMOUNT
  // ============================================================
  String _formatAmount(double amount) {
    return NumberFormat('#,##0', 'fr_FR').format(amount) + ' Ar';
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(',', '.').trim();
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }
}