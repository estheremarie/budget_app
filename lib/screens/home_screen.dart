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

class _DashboardContentState extends State<DashboardContent> {
  String _selectedAnnee = '2026';
  String _selectedPeriode = 'Mensuel';
  String _selectedMois = 'Tous les mois';
  String _selectedJour = 'Tous les jours'; // <-- NOUVEAU
  String _selectedCompte = 'Tous';
  bool _showNotifications = false;
  int _notificationCount = 0;
  
  final List<String> _annees = ['2026'];
  final List<String> _periodes = ['Mensuel', 'Trimestriel', 'Annuel'];
  final List<String> _mois = [
    'Tous les mois', 'Janvier', 'Fevrier', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Aout', 'Septembre', 'Octobre', 'Novembre', 'Decembre'
  ];
  // Liste des jours (1 à 31) + option "Tous les jours"
  final List<String> _jours = ['Tous les jours'] + List.generate(31, (i) => (i + 1).toString().padLeft(2, '0'));
  final List<String> _comptes = ['Tous', '', '', ''];

  List<Map<String, dynamic>> _transactionsData = [];
  List<Map<String, dynamic>> _notificationsList = [];

  @override
  void initState() {
    super.initState();
    // Optionnel : initialiser le filtre jour sur le jour courant si vous le souhaitez
    // final now = DateTime.now();
    // _selectedJour = now.day.toString().padLeft(2, '0');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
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
        print('📊 Utilisation de l\'historique du dashboard: ${_transactionsData.length} transactions');
      } else {
        _transactionsData = transactionProvider.historiqueTransactions;
        print('📊 Utilisation de l\'historique des transactions: ${_transactionsData.length} transactions');
      }
      print('📬 $_notificationCount notifications non lues');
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
            const Text('Supprimer la transaction', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.bluePrincipal, fontSize: 18)),
          ],
        ),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette transaction ?', style: TextStyle(fontSize: 15, color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler', style: TextStyle(fontSize: 14))),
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
                          Icon(Icons.notifications_off, size: 48, color: AppColors.textSecondary),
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
                        final date = notif['date'] ?? DateTime.now().toIso8601String();
                        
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
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeMessage(user, isSmallScreen),
                    const SizedBox(height: 16),
                    _buildFilters(isSmallScreen),
                    const SizedBox(height: 16),
                    _buildStatCards(transactionProvider, dashboardProvider, isSmallScreen),
                    const SizedBox(height: 16),
                    _buildChartSection(isSmallScreen),
                    const SizedBox(height: 16),
                    _buildExpenseDetail(isSmallScreen),
                    const SizedBox(height: 16),
                  ],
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
            child: const Icon(Icons.waving_hand, color: AppColors.bluePrincipal, size: 24),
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
                Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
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
                    border: Border.all(color: AppColors.orPrincipal.withOpacity(0.3)),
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
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                  ),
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
              child: Icon(Icons.person, color: AppColors.bluePrincipal, size: isSmallScreen ? 24 : 28),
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
                    color: _showNotifications ? AppColors.orPrincipal : AppColors.orPrincipal.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.orPrincipal.withOpacity(0.3)),
                  ),
                  child: Icon(
                    Icons.notifications,
                    color: _showNotifications ? AppColors.bluePrincipal : AppColors.orPrincipal,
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
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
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

  Widget _buildStatCards(TransactionProvider transactionProvider, DashboardProvider dashboardProvider, bool isSmallScreen) {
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
      childAspectRatio: isSmallScreen ? 1.3 : 1.6,
      children: [
        _buildStatCard(
          "Taux d'engagement",
          '${tauxEngagementPercent.toStringAsFixed(1)}%',
          AppColors.orPrincipal,
          Icons.trending_up,
          totalEngage > 0 ? '+${((totalEngage / 1500000) * 10).toStringAsFixed(1)}%' : '0%',
          Colors.green,
          AppColors.orPrincipal.withOpacity(0.1),
          subtitle: NumberFormat('#,##0', 'fr_FR').format(totalEngage) + ' Ar engagés',
        ),
        _buildStatCard(
          'Taux de liquidation',
          '${tauxLiquidationPercent.toStringAsFixed(1)}%',
          AppColors.bluePrincipal,
          Icons.payments,
          totalLiquide > 0 ? '+${((totalLiquide / totalEngage) * 8).toStringAsFixed(1)}%' : '0%',
          Colors.blue,
          AppColors.bluePrincipal.withOpacity(0.1),
          subtitle: NumberFormat('#,##0', 'fr_FR').format(totalLiquide) + ' Ar liquidés',
        ),
        _buildStatCard(
          'Opérations',
          '$totalOperations',
          const Color(0xFFFF8F00),
          Icons.receipt_long,
          totalOperations > 0 ? '+${(totalOperations * 5).toStringAsFixed(0)}%' : '0%',
          Colors.orange,
          const Color(0xFFFFF3E0),
          subtitle: 'Transactions approuvées',
        ),
        _buildStatCard(
          "Taux d'exécution",
          '${tauxMensuelPercent.toStringAsFixed(1)}%',
          const Color(0xFF2E7D32),
          Icons.calculate,
          tauxMensuelPercent > 0 ? '+${(tauxMensuelPercent * 0.03).toStringAsFixed(1)}%' : '0%',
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: variationColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(variation.contains('+') ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: variationColor),
                    const SizedBox(width: 2),
                    Text(
                      variation,
                      style: TextStyle(fontSize: 12, color: variationColor, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary.withOpacity(0.7),
                fontWeight: FontWeight.w400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }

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
        border: Border.all(
          color: AppColors.orPrincipal.withOpacity(0.15),
          width: 1,
        ),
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
                  fontSize: isSmallScreen ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.bluePrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterDropdown('Annee', _selectedAnnee, _annees, (value) => setState(() => _selectedAnnee = value!), isSmallScreen),
              _buildFilterDropdown('Periode', _selectedPeriode, _periodes, (value) => setState(() => _selectedPeriode = value!), isSmallScreen),
              _buildFilterDropdown('Mois', _selectedMois, _mois, (value) => setState(() => _selectedMois = value!), isSmallScreen),
              // NOUVEAU : filtre Jour
              _buildFilterDropdown('Jour', _selectedJour, _jours, (value) => setState(() => _selectedJour = value!), isSmallScreen),
              _buildFilterDropdown('Compte', _selectedCompte, _comptes, (value) => setState(() => _selectedCompte = value!), isSmallScreen),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(String label, String value, List<String> items, Function(String?) onChanged, bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.orPrincipal.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: DropdownButton<String>(
        value: value,
        icon: Icon(Icons.arrow_drop_down, color: AppColors.orPrincipal, size: 18),
        underline: const SizedBox(),
        isDense: true,
        style: TextStyle(
          fontSize: isSmallScreen ? 14 : 16,
          color: AppColors.bluePrincipal,
          fontWeight: FontWeight.w500,
        ),
        items: items.map((item) => DropdownMenuItem(
          value: item,
          child: Text(item, style: TextStyle(fontSize: isSmallScreen ? 14 : 16)),
        )).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ============================================================
  // GRAPHIQUE - AVEC FILTRE MOIS (et éventuellement jour)
  // ============================================================
  Widget _buildChartSection(bool isSmallScreen) {
    // 1. Filtrer par année 2026
    List<Map<String, dynamic>> chartData = _transactionsData.where((item) {
      final date = item['date'] ?? '';
      return date.contains('/2026') || date.contains('2026');
    }).toList();

    // 2. Filtrer par mois sélectionné (si différent de 'Tous les mois')
    if (_selectedMois != 'Tous les mois') {
      final Map<String, String> moisMap = {
        'Janvier': '01', 'Fevrier': '02', 'Mars': '03', 'Avril': '04',
        'Mai': '05', 'Juin': '06', 'Juillet': '07', 'Aout': '08',
        'Septembre': '09', 'Octobre': '10', 'Novembre': '11', 'Decembre': '12'
      };
      final String moisNum = moisMap[_selectedMois] ?? '';
      if (moisNum.isNotEmpty) {
        chartData = chartData.where((item) {
          final date = item['date'] ?? '';
          final parts = date.split('/');
          if (parts.length == 3) {
            return parts[1] == moisNum;
          }
          return false;
        }).toList();
      }
    }

    // (Optionnel) 3. Filtrer par jour si un jour est sélectionné
    // Si vous voulez aussi filtrer le graphique par jour, décommentez ce bloc.
    // Attention : le graphique affiche des totaux mensuels ; filtrer par jour
    // réduira les données à un seul jour.
    /*
    if (_selectedJour != 'Tous les jours') {
      chartData = chartData.where((item) {
        final date = item['date'] ?? '';
        final parts = date.split('/');
        if (parts.length == 3) {
          return parts[0] == _selectedJour;
        }
        return false;
      }).toList();
    }
    */

    if (chartData.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, AppColors.orPrincipal.withOpacity(0.03)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.orPrincipal.withOpacity(0.15),
            width: 1,
          ),
          boxShadow: [AppColors.shadowOr],
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.bar_chart, size: 48, color: AppColors.textSecondary),
              SizedBox(height: 8),
              Text(
                'Aucune transaction pour cette période',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Regrouper par mois (reste inchangé)
    int maxMontant = 0;
    final Map<String, double> monthMap = {};
    for (var item in chartData) {
      final date = item['date'] ?? '';
      if (date.isNotEmpty && date.length >= 5) {
        final month = date.substring(3, 5);
        final montant = item['montant_liquider']?.toDouble() ?? 0;
        monthMap[month] = (monthMap[month] ?? 0) + montant;
      }
    }

    final monthNames = {
      '01': 'Jan', '02': 'Fev', '03': 'Mar', '04': 'Avr', '05': 'Mai', '06': 'Juin',
      '07': 'Juil', '08': 'Aout', '09': 'Sep', '10': 'Oct', '11': 'Nov', '12': 'Dec'
    };
    List<Map<String, dynamic>> monthlyData = [];
    for (var entry in monthMap.entries) {
      monthlyData.add({
        'mois': monthNames[entry.key] ?? entry.key,
        'montant_liquider': entry.value
      });
    }
    final monthOrder = ['Jan', 'Fev', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Aout', 'Sep', 'Oct', 'Nov', 'Dec'];
    monthlyData.sort((a, b) {
      final indexA = monthOrder.indexOf(a['mois'] ?? '');
      final indexB = monthOrder.indexOf(b['mois'] ?? '');
      return indexA.compareTo(indexB);
    });

    for (var d in monthlyData) {
      final montant = d['montant_liquider'] ?? 0;
      if (montant is int && montant > maxMontant) maxMontant = montant;
      else if (montant is double && montant > maxMontant) maxMontant = montant.toInt();
    }

    final displayData = monthlyData.isNotEmpty ? monthlyData : chartData;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, AppColors.orPrincipal.withOpacity(0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.orPrincipal.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [AppColors.shadowOr],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.bar_chart, color: AppColors.orPrincipal, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Visualisation des Liquidations 2026',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 18 : 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.bluePrincipal,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientOr,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _selectedPeriode,
                  style: TextStyle(fontSize: 13, color: AppColors.bluePrincipal, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (displayData.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('Aucune donnée pour cette période', style: TextStyle(fontSize: 16)),
              ),
            )
          else
            SizedBox(
              height: isSmallScreen ? 180 : 250,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: displayData.map((data) {
                  final String mois = data['mois'] ?? 'Mois';
                  dynamic montantValue = data['montant_liquider'] ?? 0;
                  final int montant = montantValue is int ? montantValue : (montantValue is double ? montantValue.toInt() : 0);
                  final double hauteur = maxMontant > 0 ? (montant / maxMontant) * (isSmallScreen ? 120 : 190) : 0.0;
                  final bool isMax = montant == maxMontant && maxMontant > 0;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (montant > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: isMax ? AppColors.orPrincipal : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${NumberFormat('#,##0', 'fr_FR').format(montant)} Ar',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 8 : 10,
                                fontWeight: isMax ? FontWeight.bold : FontWeight.w500,
                                color: isMax ? AppColors.bluePrincipal : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        const SizedBox(height: 2),
                        Container(
                          height: hauteur > 3.0 ? hauteur : 3.0,
                          width: isSmallScreen ? 16 : 30,
                          decoration: BoxDecoration(
                            gradient: isMax ? AppColors.gradientOr : LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [AppColors.orPrincipal.withOpacity(0.5), AppColors.orPrincipal.withOpacity(0.2)],
                            ),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(isSmallScreen ? 3 : 6)),
                            boxShadow: isMax ? [AppColors.shadowOr] : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mois,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 10 : 12,
                            fontWeight: isMax ? FontWeight.bold : FontWeight.w500,
                            color: isMax ? AppColors.orPrincipal : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // HISTORIQUE - AVEC FILTRE MOIS ET JOUR
  // ============================================================
  Widget _buildExpenseDetail(bool isSmallScreen) {
    // 1. Filtrer par année 2026
    List<Map<String, dynamic>> historyData = _transactionsData.where((item) {
      final date = item['date'] ?? '';
      return date.contains('/2026') || date.contains('2026');
    }).toList();

    // 2. Filtrer par mois sélectionné (si différent de 'Tous les mois')
    if (_selectedMois != 'Tous les mois') {
      final Map<String, String> moisMap = {
        'Janvier': '01', 'Fevrier': '02', 'Mars': '03', 'Avril': '04',
        'Mai': '05', 'Juin': '06', 'Juillet': '07', 'Aout': '08',
        'Septembre': '09', 'Octobre': '10', 'Novembre': '11', 'Decembre': '12'
      };
      final String moisNum = moisMap[_selectedMois] ?? '';
      if (moisNum.isNotEmpty) {
        historyData = historyData.where((item) {
          final date = item['date'] ?? '';
          final parts = date.split('/');
          if (parts.length == 3) {
            return parts[1] == moisNum;
          }
          return false;
        }).toList();
      }
    }

    // 3. Filtrer par jour sélectionné (si différent de 'Tous les jours')
    if (_selectedJour != 'Tous les jours') {
      historyData = historyData.where((item) {
        final date = item['date'] ?? '';
        final parts = date.split('/');
        if (parts.length == 3) {
          return parts[0] == _selectedJour;
        }
        return false;
      }).toList();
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
        border: Border.all(
          color: AppColors.orPrincipal.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [AppColors.shadowOr],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, color: AppColors.orPrincipal, size: 22),
              const SizedBox(width: 8),
              Text(
                _selectedMois == 'Tous les mois' && _selectedJour == 'Tous les jours'
                    ? 'Historique des Transactions 2026'
                    : _selectedMois != 'Tous les mois' && _selectedJour != 'Tous les jours'
                        ? 'Historique - $_selectedMois 2026 (Jour $_selectedJour)'
                        : _selectedMois != 'Tous les mois'
                            ? 'Historique - $_selectedMois 2026'
                            : 'Historique - Jour $_selectedJour 2026',
                style: TextStyle(
                  fontSize: isSmallScreen ? 18 : 20,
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
                  '${historyData.length} transactions',
                  style: TextStyle(fontSize: 13, color: AppColors.orPrincipal, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (historyData.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Column(
                  children: [
                    Icon(Icons.inbox, size: 48, color: AppColors.textSecondary),
                    SizedBox(height: 8),
                    Text(
                      'Aucune transaction pour cette période',
                      style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: isSmallScreen ? 12 : 20,
                headingRowColor: MaterialStateProperty.resolveWith(
                  (states) => AppColors.orPrincipal.withOpacity(0.15),
                ),
                headingTextStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.bluePrincipal,
                  fontSize: 15,
                ),
                dataRowColor: MaterialStateProperty.resolveWith((states) => Colors.white),
                columns: const [
                  DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                  DataColumn(label: Text('Montant liquidé', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                  DataColumn(label: Text('', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                ],
                rows: historyData.asMap().entries.map((entry) {
                  final index = entry.key;
                  final data = entry.value;
                  int maxMontant = 0;
                  for (var d in historyData) {
                    final montant = d['montant_liquider'] ?? 0;
                    if (montant is int && montant > maxMontant) maxMontant = montant;
                    else if (montant is double && montant > maxMontant) maxMontant = montant.toInt();
                  }
                  dynamic montantValue = data['montant_liquider'] ?? 0;
                  final int montant = montantValue is int ? montantValue : (montantValue is double ? montantValue.toInt() : 0);
                  final bool isMax = montant == maxMontant && maxMontant > 0;
                  final int id = data['id'] ?? index + 1;
                  return DataRow(
                    color: MaterialStateProperty.resolveWith(
                      (states) => index % 2 == 0 ? AppColors.orPrincipal.withOpacity(0.05) : Colors.white,
                    ),
                    cells: [
                      DataCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              data['date'] ?? 'N/A',
                              style: TextStyle(
                                fontWeight: isMax ? FontWeight.bold : FontWeight.normal,
                                color: isMax ? AppColors.orPrincipal : AppColors.bluePrincipal,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              data['date_complete'] ?? '',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary.withOpacity(0.7)),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isMax ? AppColors.orPrincipal.withOpacity(0.1) : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                            border: isMax ? Border.all(color: AppColors.orPrincipal.withOpacity(0.2)) : null,
                          ),
                          child: Text(
                            '${NumberFormat('#,##0', 'fr_FR').format(montant)} Ar',
                            style: TextStyle(
                              fontWeight: isMax ? FontWeight.bold : FontWeight.w600,
                              color: isMax ? AppColors.orPrincipal : AppColors.bluePrincipal,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _deleteTransaction(id),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.error.withOpacity(0.2)),
                              ),
                              child: Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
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
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ComptesScreen()));
          } else if (index == 2) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => transactions.TransactionsScreen()));
          } else if (index == 3) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const PerformanceAnalyseScreen()));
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
}