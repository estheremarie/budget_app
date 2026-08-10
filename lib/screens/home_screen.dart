// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/compte_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/dashboard_provider.dart';
import '../utils/constants.dart';
import '../widgets/sidebar.dart';
import 'comptes_screen.dart';
import 'transactions_screen.dart' as transactions;
import 'performance_analyse_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> _screens = [
    const DashboardContent(),
    const ComptesScreen(),
    transactions.TransactionsScreen(),
    const PerformanceAnalyseScreen(),
  ];

  void _onSidebarTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _scaffoldKey.currentState?.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: Sidebar(
        selectedIndex: _selectedIndex,
        onItemTap: _onSidebarTap,
      ),
      body: _screens[_selectedIndex],
    );
  }
}

// ============================================================
// DASHBOARD CONTENT
// ============================================================
class DashboardContent extends StatefulWidget {
  const DashboardContent({super.key});

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent>
    with SingleTickerProviderStateMixin {
  String _selectedAnnee = '2026';
  String _selectedPeriode = 'Mensuel';
  String _selectedMois = 'Tous les mois';
  String _selectedCompte = 'Tous';
  bool _showNotifications = false;
  int _notificationCount = 0;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<String> _annees = ['2026'];
  final List<String> _periodes = ['Mensuel', 'Trimestriel', 'Annuel'];
  final List<String> _mois = [
    'Tous les mois', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];
  final List<String> _comptes = [
    'Tous',
    '6561 - Frais de soins',
    '6562 - Transport',
    '6563 - Restauration'
  ];

  List<Map<String, dynamic>> _transactionsData = [];
  List<Map<String, dynamic>> _notificationsList = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final transactionProvider = context.read<TransactionProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final compteProvider = context.read<CompteProvider>();

    await Future.wait<dynamic>([
      transactionProvider.loadTransactions(),
      dashboardProvider.loadDashboard(),
      compteProvider.loadComptes(annee: _selectedAnnee),
    ]);

    setState(() {
      _notificationCount = dashboardProvider.notificationCount;
      _notificationsList = dashboardProvider.notifications;

      if (dashboardProvider.historique.isNotEmpty) {
        _transactionsData = dashboardProvider.historique;
      } else {
        _transactionsData = transactionProvider.historiqueTransactions;
      }
      _animationController.forward();
    });
  }

  Future<void> _deleteTransaction(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber, color: AppColors.error, size: 28),
            const SizedBox(width: 10),
            const Text('Supprimer la transaction',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.bluePrincipal,
                    fontSize: 18)),
          ],
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer cette transaction ?',
          style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler', style: TextStyle(fontSize: 14))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer', style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() {
        _transactionsData.removeWhere((item) => item['id'] == id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Transaction supprimée avec succès !'),
          backgroundColor: AppColors.orPrincipal,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  String _getTodayDate() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  void _showNotificationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            backgroundColor: Colors.white,
            title: Row(
              children: [
                Icon(Icons.notifications, color: AppColors.orPrincipal, size: 28),
                const SizedBox(width: 10),
                Text(
                  'Notifications',
                  style: TextStyle(
                    color: AppColors.bluePrincipal,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const Spacer(),
                if (_notificationsList.isNotEmpty)
                  TextButton(
                    onPressed: () async {
                      final dashboardProvider = context.read<DashboardProvider>();
                      await dashboardProvider.markAllNotificationsAsRead();
                      setStateDialog(() {
                        _notificationCount = 0;
                        _notificationsList = [];
                      });
                      if (mounted) Navigator.pop(context);
                    },
                    child: Text(
                      'Tout lire',
                      style: TextStyle(
                        color: AppColors.orPrincipal,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
              ],
            ),
            content: _notificationsList.isEmpty
                ? SizedBox(
                    height: 120,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off,
                              size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: 8),
                          Text(
                            'Aucune notification',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : SizedBox(
                    width: double.maxFinite,
                    height: 400,
                    child: ListView.builder(
                      itemCount: _notificationsList.length,
                      itemBuilder: (context, index) {
                        final notif = _notificationsList[index];
                        final type = notif['type'] ?? 'info';
                        final message = notif['message'] ?? 'Notification';
                        final date =
                            notif['date'] ?? DateTime.now().toIso8601String();

                        IconData icon;
                        Color color;
                        switch (type) {
                          case 'success':
                            icon = Icons.check_circle;
                            color = Colors.green;
                            break;
                          case 'danger':
                            icon = Icons.error;
                            color = AppColors.error;
                            break;
                          case 'warning':
                            icon = Icons.warning;
                            color = Colors.orange;
                            break;
                          default:
                            icon = Icons.info;
                            color = AppColors.orPrincipal;
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.grey.shade200,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: color.withOpacity(0.1),
                                child: Icon(icon, color: color, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      message,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.bluePrincipal,
                                      ),
                                    ),
                                    Text(
                                      _formatNotificationDate(date),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (notif['etat'] == false)
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.orPrincipal,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Fermer',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatNotificationDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inDays > 0) {
        return 'Il y a ${diff.inDays} jour(s)';
      } else if (diff.inHours > 0) {
        return 'Il y a ${diff.inHours} heure(s)';
      } else if (diff.inMinutes > 0) {
        return 'Il y a ${diff.inMinutes} minute(s)';
      } else {
        return 'À l\'instant';
      }
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final transactionProvider = context.watch<TransactionProvider>();
    final dashboardProvider = context.watch<DashboardProvider>();
    final user = authProvider.user;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    _notificationCount = dashboardProvider.notificationCount;
    _notificationsList = dashboardProvider.notifications;

    return Container(
      color: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, user, isSmallScreen),
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeMessage(user, isSmallScreen),
                      const SizedBox(height: 16),
                      _buildFilters(isSmallScreen),
                      const SizedBox(height: 16),
                      _buildStatCards(transactionProvider, dashboardProvider,
                          isSmallScreen),
                      const SizedBox(height: 16),
                      _buildLiquidationTable(isSmallScreen),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            _buildCustomFooter(context, isSmallScreen),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeMessage(dynamic user, bool isSmallScreen) {
    String greeting = 'Bonjour';
    String roleMessage = '';

    final hour = DateTime.now().hour;
    if (hour < 12) {
      greeting = '🌅 Bonjour';
    } else if (hour < 18) {
      greeting = '☀️ Bon après-midi';
    } else {
      greeting = '🌙 Bonsoir';
    }

    if (user?.role != null) {
      final role = user!.role.toLowerCase();
      if (role.contains('admin') || role.contains('administrateur')) {
        roleMessage = 'Administrateur Régional';
      } else if (role.contains('chef') && role.contains('baf')) {
        roleMessage = 'Chef BAF';
      } else if (role.contains('chef') && role.contains('srb')) {
        roleMessage = 'Chef SRB';
      } else if (role.contains('comptable')) {
        roleMessage = 'Comptable Régionale';
      } else {
        roleMessage = user.role;
      }
    }

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.bluePrincipal.withOpacity(0.05),
            AppColors.orPrincipal.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.orPrincipal.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AppColors.gradientOr,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.waving_hand,
                color: AppColors.bluePrincipal, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting, ${user?.fullName ?? 'Utilisateur'}',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.bluePrincipal,
                  ),
                ),
                Text(
                  '👤 $roleMessage • En ligne',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 15,
                    color: AppColors.orPrincipal,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 8,
                    height: 8,
                    decoration:
                        const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                const SizedBox(width: 4),
                Text(
                  'En ligne',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : 13,
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, dynamic user, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: AppColors.gradientBleuFonce,
        boxShadow: [
          BoxShadow(
            color: AppColors.bluePrincipal.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        children: [
          Builder(
            builder: (context) {
              return GestureDetector(
                onTap: () {
                  Scaffold.of(context).openDrawer();
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.orPrincipal.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: AppColors.orPrincipal.withOpacity(0.3)),
                  ),
                  child: Icon(Icons.menu, color: AppColors.orPrincipal, size: 24),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tableau de bord',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.orClair,
                  ),
                ),
                Text(
                  'Suivi en temps reel',
                  style: TextStyle(fontSize: 15, color: Colors.white70),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: AppColors.gradientOr,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [AppColors.shadowOr],
            ),
            child: CircleAvatar(
              radius: isSmallScreen ? 20 : 24,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Icon(Icons.person,
                  color: AppColors.bluePrincipal,
                  size: isSmallScreen ? 24 : 28),
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  _showNotificationDialog(context);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _showNotifications
                        ? AppColors.orPrincipal
                        : AppColors.orPrincipal.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: AppColors.orPrincipal.withOpacity(0.3)),
                  ),
                  child: Icon(
                    Icons.notifications,
                    color: _showNotifications
                        ? AppColors.bluePrincipal
                        : AppColors.orPrincipal,
                    size: 24,
                  ),
                ),
              ),
              if (_notificationCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration:
                        const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Text(
                      _notificationCount > 9 ? '9+' : '$_notificationCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCards(TransactionProvider transactionProvider,
      DashboardProvider dashboardProvider, bool isSmallScreen) {
    final totalEngage = transactionProvider.totalEngage;
    final totalLiquide = transactionProvider.totalLiquide;
    final totalOperations = transactionProvider.totalOperations;
    final tauxMensuel = transactionProvider.tauxMensuel;
    final tauxEngagement = transactionProvider.tauxEngagement;
    final tauxLiquidation = transactionProvider.tauxLiquidation;

    final tauxEngagementPercent = tauxEngagement * 100;
    final tauxLiquidationPercent = tauxLiquidation * 100;
    final tauxMensuelPercent = tauxMensuel * 100;

    return GridView.count(
      crossAxisCount: isSmallScreen ? 2 : 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: isSmallScreen ? 1.2 : 1.5,
      children: [
        _buildStatCard(
          "Taux d'engagement",
          '${tauxEngagementPercent.toStringAsFixed(1)}%',
          AppColors.orPrincipal,
          Icons.trending_up,
          totalEngage > 0
              ? '+${((totalEngage / 1500000) * 10).toStringAsFixed(1)}%'
              : '0%',
          Colors.green,
          AppColors.orPrincipal.withOpacity(0.1),
          subtitle: NumberFormat('#,##0', 'fr_FR').format(totalEngage) + ' Ar',
        ),
        _buildStatCard(
          'Taux de liquidation',
          '${tauxLiquidationPercent.toStringAsFixed(1)}%',
          AppColors.bluePrincipal,
          Icons.payments,
          totalLiquide > 0
              ? '+${((totalLiquide / totalEngage) * 8).toStringAsFixed(1)}%'
              : '0%',
          Colors.blue,
          AppColors.bluePrincipal.withOpacity(0.1),
          subtitle: NumberFormat('#,##0', 'fr_FR').format(totalLiquide) + ' Ar',
        ),
        _buildStatCard(
          'Opérations',
          '$totalOperations',
          const Color(0xFFFF8F00),
          Icons.receipt_long,
          totalOperations > 0
              ? '+${(totalOperations * 5).toStringAsFixed(0)}%'
              : '0%',
          Colors.orange,
          const Color(0xFFFFF3E0),
          subtitle: 'Transactions approuvées',
        ),
        _buildStatCard(
          "Taux d'exécution",
          '${tauxMensuelPercent.toStringAsFixed(1)}%',
          const Color(0xFF2E7D32),
          Icons.calculate,
          tauxMensuelPercent > 0
              ? '+${(tauxMensuelPercent * 0.03).toStringAsFixed(1)}%'
              : '0%',
          Colors.green,
          const Color(0xFFE8F5E9),
          subtitle: "Taux d'exécution mensuel",
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    Color color,
    IconData icon,
    String variation,
    Color variationColor,
    Color bgColor, {
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, color.withOpacity(0.04)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.15), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.12),
            spreadRadius: 1,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: variationColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(
                      variation.contains('+')
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      size: 12,
                      color: variationColor,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      variation,
                      style: TextStyle(
                          fontSize: 11,
                          color: variationColor,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            title,
            style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary.withOpacity(0.7),
                fontWeight: FontWeight.w400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTRES AVEC LOGIQUE MENSUEL/TRIMESTRIEL/ANNUEL
  // ============================================================
  Widget _buildFilters(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, AppColors.orPrincipal.withOpacity(0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.orPrincipal.withOpacity(0.15)),
        boxShadow: [AppColors.shadowOr],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.filter_list, color: AppColors.orPrincipal, size: 20),
              const SizedBox(width: 8),
              Text(
                'Filtres',
                style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.bluePrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterDropdown('Année', _selectedAnnee, _annees,
                  (value) => setState(() => _selectedAnnee = value!), isSmallScreen),
              _buildFilterDropdown('Période', _selectedPeriode, _periodes,
                  (value) {
                    setState(() {
                      _selectedPeriode = value!;
                      if (_selectedPeriode != 'Mensuel') {
                        _selectedMois = 'Tous les mois';
                      }
                    });
                  }, isSmallScreen),
              if (_selectedPeriode == 'Mensuel')
                _buildFilterDropdown('Mois', _selectedMois, _mois,
                    (value) => setState(() => _selectedMois = value!), isSmallScreen),
              _buildFilterDropdown('Compte', _selectedCompte, _comptes,
                  (value) => setState(() => _selectedCompte = value!), isSmallScreen),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(String label, String value, List<String> items,
      Function(String?) onChanged, bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.orPrincipal.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: DropdownButton<String>(
        value: value,
        icon: Icon(Icons.arrow_drop_down, color: AppColors.orPrincipal, size: 20),
        underline: const SizedBox(),
        isDense: true,
        style: TextStyle(
          fontSize: isSmallScreen ? 13 : 15,
          color: AppColors.bluePrincipal,
          fontWeight: FontWeight.w500,
        ),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(
              item,
              style: TextStyle(fontSize: isSmallScreen ? 13 : 15),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ============================================================
  // TABLEAU PROFESSIONNEL DES LIQUIDATIONS
  // ============================================================
  Widget _buildLiquidationTable(bool isSmallScreen) {
    List<Map<String, dynamic>> filteredData = _transactionsData.where((item) {
      final date = item['date'] ?? '';
      return date.contains('/2026') || date.contains('2026');
    }).toList();

    // Appliquer les filtres de période
    if (_selectedPeriode == 'Mensuel' && _selectedMois != 'Tous les mois') {
      final Map<String, String> moisMap = {
        'Janvier': '01', 'Février': '02', 'Mars': '03', 'Avril': '04',
        'Mai': '05', 'Juin': '06', 'Juillet': '07', 'Août': '08',
        'Septembre': '09', 'Octobre': '10', 'Novembre': '11', 'Décembre': '12'
      };
      final String moisNum = moisMap[_selectedMois] ?? '';
      if (moisNum.isNotEmpty) {
        filteredData = filteredData.where((item) {
          final date = item['date'] ?? '';
          final parts = date.split('/');
          if (parts.length == 3) {
            return parts[1] == moisNum;
          }
          return false;
        }).toList();
      }
    } else if (_selectedPeriode == 'Trimestriel') {
      final now = DateTime.now();
      final currentQuarter = ((now.month - 1) ~/ 3) + 1;
      final List<String> quarterMonths = [];
      final startMonth = (currentQuarter - 1) * 3 + 1;
      final endMonth = currentQuarter * 3;
      for (int m = startMonth; m <= endMonth; m++) {
        quarterMonths.add(m.toString().padLeft(2, '0'));
      }
      filteredData = filteredData.where((item) {
        final date = item['date'] ?? '';
        final parts = date.split('/');
        if (parts.length == 3) {
          return quarterMonths.contains(parts[1]);
        }
        return false;
      }).toList();
    }

    // Regrouper par mois
    final Map<String, double> monthlyTotals = {};
    for (var item in filteredData) {
      final date = item['date'] ?? '';
      if (date.isNotEmpty && date.length >= 5) {
        final month = date.substring(3, 5);
        final montant = item['montant_liquider']?.toDouble() ?? 0;
        monthlyTotals[month] = (monthlyTotals[month] ?? 0) + montant;
      }
    }

    if (monthlyTotals.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, AppColors.orPrincipal.withOpacity(0.03)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.orPrincipal.withOpacity(0.15)),
          boxShadow: [AppColors.shadowOr],
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.pie_chart_outline, size: 48, color: AppColors.textSecondary),
              SizedBox(height: 8),
              Text(
                'Aucune liquidation pour cette période',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    final monthOrder = ['01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12'];
    final monthShortNames = {
      '01': 'Jan', '02': 'Fév', '03': 'Mar', '04': 'Avr',
      '05': 'Mai', '06': 'Juin', '07': 'Juil', '08': 'Août',
      '09': 'Sep', '10': 'Oct', '11': 'Nov', '12': 'Déc'
    };

    final sortedMonths = monthlyTotals.keys.toList()
      ..sort((a, b) => monthOrder.indexOf(a).compareTo(monthOrder.indexOf(b)));

    double grandTotal = 0;
    for (var total in monthlyTotals.values) {
      grandTotal += total;
    }

    String title = 'Liquidations mensuelles 2026';
    if (_selectedPeriode == 'Mensuel' && _selectedMois != 'Tous les mois') {
      title = 'Liquidations - $_selectedMois 2026';
    } else if (_selectedPeriode == 'Trimestriel') {
      final now = DateTime.now();
      final quarter = ((now.month - 1) ~/ 3) + 1;
      title = 'Liquidations - Trimestre $quarter 2026';
    } else if (_selectedPeriode == 'Annuel') {
      title = 'Liquidations annuelles 2026';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, AppColors.orPrincipal.withOpacity(0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.orPrincipal.withOpacity(0.15)),
        boxShadow: [AppColors.shadowOr],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre
          Row(
            children: [
              Icon(Icons.table_chart, color: AppColors.orPrincipal, size: 22),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.bluePrincipal,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.orPrincipal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.orPrincipal.withOpacity(0.2)),
                ),
                child: Text(
                  '${filteredData.length} transactions',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.orPrincipal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tableau récapitulatif
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.orPrincipal.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                // En-tête
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradientOr,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Mois',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 13 : 15,
                            color: AppColors.bluePrincipal,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          'Montant liquidé',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 13 : 15,
                            color: AppColors.bluePrincipal,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Taux',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 13 : 15,
                            color: AppColors.bluePrincipal,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ),

                // Lignes
                ...sortedMonths.asMap().entries.map((entry) {
                  final index = entry.key;
                  final month = entry.value;
                  final montant = monthlyTotals[month] ?? 0;
                  final pourcentage = grandTotal > 0 ? (montant / grandTotal) * 100 : 0;
                  final bool isMax = montant == monthlyTotals.values.reduce((a, b) => a > b ? a : b);

                  return Container(
                    color: index % 2 == 0
                        ? Colors.white
                        : AppColors.orPrincipal.withOpacity(0.04),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: isMax ? AppColors.orPrincipal : AppColors.bluePrincipal,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                monthShortNames[month] ?? month,
                                style: TextStyle(
                                  fontWeight: isMax ? FontWeight.bold : FontWeight.w600,
                                  fontSize: isSmallScreen ? 13 : 15,
                                  color: isMax ? AppColors.orPrincipal : AppColors.bluePrincipal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            NumberFormat('#,##0', 'fr_FR').format(montant) + ' Ar',
                            style: TextStyle(
                              fontWeight: isMax ? FontWeight.bold : FontWeight.w600,
                              fontSize: isSmallScreen ? 13 : 15,
                              color: isMax ? AppColors.orPrincipal : AppColors.bluePrincipal,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 60,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: FractionallySizedBox(
                                  widthFactor: pourcentage / 100,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          isMax ? AppColors.orPrincipal : AppColors.bluePrincipal,
                                          isMax ? AppColors.orPrincipal.withOpacity(0.6) : AppColors.bluePrincipal.withOpacity(0.6),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${pourcentage.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 12 : 14,
                                  fontWeight: isMax ? FontWeight.bold : FontWeight.w500,
                                  color: isMax ? AppColors.orPrincipal : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),

                // Total
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.bluePrincipal.withOpacity(0.08),
                        AppColors.orPrincipal.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    border: Border(
                      top: BorderSide(
                        color: AppColors.orPrincipal.withOpacity(0.2),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'TOTAL',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 14 : 16,
                            color: AppColors.bluePrincipal,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          NumberFormat('#,##0', 'fr_FR').format(grandTotal) + ' Ar',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 14 : 16,
                            color: AppColors.orPrincipal,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '100%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 14 : 16,
                            color: AppColors.orPrincipal,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Pied de tableau - indicateurs
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.bluePrincipal.withOpacity(0.04),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.orPrincipal.withOpacity(0.1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildIndicator(
                  'Total liquidé',
                  NumberFormat('#,##0', 'fr_FR').format(grandTotal) + ' Ar',
                  AppColors.orPrincipal,
                  isSmallScreen,
                ),
                _buildIndicator(
                  'Nombre de mois',
                  '${sortedMonths.length}',
                  AppColors.bluePrincipal,
                  isSmallScreen,
                ),
                _buildIndicator(
                  'Transactions',
                  '${filteredData.length}',
                  Colors.green.shade700,
                  isSmallScreen,
                ),
                _buildIndicator(
                  'Moyenne par mois',
                  NumberFormat('#,##0', 'fr_FR').format(sortedMonths.isNotEmpty ? grandTotal / sortedMonths.length : 0) + ' Ar',
                  AppColors.bluePrincipal,
                  isSmallScreen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(String label, String value, Color color, bool isSmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 10 : 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomFooter(BuildContext context, bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bluePrincipal,
        boxShadow: [
          BoxShadow(
            color: AppColors.bluePrincipal.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.bluePrincipal,
        selectedItemColor: AppColors.orPrincipal,
        unselectedItemColor: Colors.white54,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: isSmallScreen ? 11 : 13,
          color: AppColors.orPrincipal,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: isSmallScreen ? 11 : 13,
          color: Colors.white54,
        ),
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) {
            // Déjà sur le tableau de bord
          } else if (index == 1) {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => const ComptesScreen()));
          } else if (index == 2) {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => transactions.TransactionsScreen()));
          } else if (index == 3) {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => const PerformanceAnalyseScreen()));
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined, size: 24),
            activeIcon: Icon(Icons.dashboard, size: 24),
            label: 'Tableau de bord',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined, size: 24),
            activeIcon: Icon(Icons.account_balance_wallet, size: 24),
            label: 'Comptes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz_outlined, size: 24),
            activeIcon: Icon(Icons.swap_horiz, size: 24),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined, size: 24),
            activeIcon: Icon(Icons.analytics, size: 24),
            label: 'Analyse & Performance',
          ),
        ],
      ),
    );
  }

  int _getDaysInMonth(int year, int month) {
    if (month < 1 || month > 12) return 30;
    if (month == 2) {
      return 28;
    }
    if ([4, 6, 9, 11].contains(month)) return 30;
    return 31;
  }
}