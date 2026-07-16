// lib/widgets/sidebar.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/comptes_screen.dart';
import '../screens/transactions_screen.dart';

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTap;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Drawer(
      width: isSmallScreen ? 280 : 320,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0D1B2A),
              const Color(0xFF1B2E4A),
              const Color(0xFF1A2A3A),
              const Color(0xFF0F1E2F),
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: Column(
          children: [
            // HEADER SIDEBAR AVEC LOGO SRB - SIMPLE
            Container(
              padding: EdgeInsets.symmetric(
                vertical: isSmallScreen ? 20 : 28,
                horizontal: 16,
              ),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFFD4AF37).withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  // ✅ Logo SRB - SIMPLE, SANS FORME RONDE, SANS OMBRE
                  Container(
                    width: isSmallScreen ? 80 : 100,
                    height: isSmallScreen ? 80 : 100,
                    child: Image.asset(
                      'assets/images/SRB.jpg',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.transparent,
                          child: Icon(
                            Icons.account_balance,
                            size: isSmallScreen ? 50 : 60,
                            color: const Color(0xFFD4AF37),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Titre SRB
                  Column(
                    children: [
                      Text(
                        'SERVICE REGIONAL',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 13 : 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFD4AF37),
                          letterSpacing: 2.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        'DU BUDGET',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 13 : 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFD4AF37),
                          letterSpacing: 2.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Sous-titre
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withOpacity(0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "Système d'Exécution Budgétaire",
                      style: TextStyle(
                        fontSize: isSmallScreen ? 8 : 10,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFF5D77B),
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Séparateur doré simple
                  Container(
                    height: 1,
                    width: 50,
                    color: const Color(0xFFD4AF37).withOpacity(0.3),
                  ),
                ],
              ),
            ),
            
            // LISTE DES MENUS
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 12 : 16, horizontal: 12),
                children: [
                  // Menu Tableau de bord
                  _buildMenuItem(
                    icon: Icons.dashboard_outlined,
                    selectedIcon: Icons.dashboard,
                    title: 'Tableau de bord',
                    index: 0,
                    context: context,
                    isSmallScreen: isSmallScreen,
                  ),
                  // Menu Comptes
                  _buildMenuItem(
                    icon: Icons.account_balance_wallet_outlined,
                    selectedIcon: Icons.account_balance_wallet,
                    title: 'Comptes',
                    index: 1,
                    context: context,
                    isSmallScreen: isSmallScreen,
                  ),
                  // Menu Transactions
                  _buildMenuItem(
                    icon: Icons.swap_horiz_outlined,
                    selectedIcon: Icons.swap_horiz,
                    title: 'Transactions',
                    index: 2,
                    context: context,
                    isSmallScreen: isSmallScreen,
                  ),
                  // Menu Analyse & Performance
                  _buildMenuItem(
                    icon: Icons.analytics_outlined,
                    selectedIcon: Icons.analytics,
                    title: 'Analyse & Performance',
                    index: 3,
                    context: context,
                    isSmallScreen: isSmallScreen,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Divider simple
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: Colors.white.withOpacity(0.08),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // ✅ PROFIL UTILISATEUR EN BAS
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        // Avatar simple
                        CircleAvatar(
                          radius: isSmallScreen ? 18 : 22,
                          backgroundColor: const Color(0xFFD4AF37),
                          child: Text(
                            user?.fullName?.isNotEmpty == true 
                                ? user!.fullName[0].toUpperCase() 
                                : user?.username?.substring(0, 1).toUpperCase() ?? 'U',
                            style: TextStyle(
                              color: const Color(0xFF0D1B2A),
                              fontWeight: FontWeight.bold,
                              fontSize: isSmallScreen ? 14 : 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.fullName ?? user?.username ?? 'Utilisateur',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: isSmallScreen ? 12 : 14,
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
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'En ligne',
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 9 : 10,
                                      color: Colors.green.shade300,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD4AF37).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      user?.role ?? 'Rôle',
                                      style: TextStyle(
                                        fontSize: isSmallScreen ? 8 : 9,
                                        color: const Color(0xFFF5D77B),
                                        fontWeight: FontWeight.w500,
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
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // ✅ BOUTON DECONNEXION
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => _showLogoutDialog(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.15),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.logout,
                              color: Colors.red.shade300,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Déconnexion',
                                style: TextStyle(
                                  color: Colors.red.shade300,
                                  fontSize: isSmallScreen ? 12 : 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.red.shade300.withOpacity(0.4),
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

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
      decoration: BoxDecoration(
        color: isSelected 
            ? const Color(0xFFD4AF37).withOpacity(0.10)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: isSelected
            ? Border(
                left: BorderSide(
                  color: const Color(0xFFD4AF37),
                  width: 3,
                ),
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () {
            Navigator.pop(context);
            onItemTap(index);
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Icon(
                  isSelected ? selectedIcon : icon,
                  color: isSelected 
                      ? const Color(0xFFD4AF37) 
                      : Colors.white.withOpacity(0.6),
                  size: isSmallScreen ? 20 : 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isSelected 
                          ? const Color(0xFFD4AF37) 
                          : Colors.white.withOpacity(0.8),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: isSmallScreen ? 13 : 14,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 3,
                    height: 20,
                    color: const Color(0xFFD4AF37),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
              Icon(
                Icons.logout,
                color: Colors.red.shade400,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'Déconnexion',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          content: Text(
            'Êtes-vous sûr de vouloir vous déconnecter ?',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Annuler',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontWeight: FontWeight.w600,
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
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: const Text('Déconnecter'),
            ),
          ],
        );
      },
    );
  }
}