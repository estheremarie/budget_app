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
import 'transactions_screen.dart';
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
    const TransactionsScreen(),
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
  String _selectedAnnee = '2025';
  String _selectedPeriode = 'Mensuel';
  String _selectedMois = 'Tous les mois';
  String _selectedCompte = 'Tous';
  bool _showNotifications = false;
  int _notificationCount = 0;
  
  final List<String> _annees = ['2022', '2023', '2024', '2025'];
  final List<String> _periodes = ['Mensuel', 'Trimestriel', 'Annuel'];
  final List<String> _mois = [
    'Tous les mois', 'Janvier', 'Fevrier', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Aout', 'Septembre', 'Octobre', 'Novembre', 'Decembre'
  ];
  final List<String> _comptes = ['Tous', '6561 - Frais de soins', '6562 - Transport', '6563 - Restauration'];

  List<Map<String, dynamic>> _transactionsData = [];

  // Liste des notifications
  final List<Map<String, dynamic>> _notifications = [
    {'id': 1, 'message': 'Nouvelle demande de transaction en attente', 'type': 'info', 'lu': false, 'date': '2026-07-03 10:30', 'icon': Icons.pending_actions},
    {'id': 2, 'message': 'Transaction #TRX-001 approuvée', 'type': 'success', 'lu': false, 'date': '2026-07-03 09:15', 'icon': Icons.check_circle},
    {'id': 3, 'message': 'Transaction #TRX-002 refusée', 'type': 'danger', 'lu': false, 'date': '2026-07-03 08:45', 'icon': Icons.cancel},
    {'id': 4, 'message': 'Crédit proche de l\'épuisement - Chapitre 32', 'type': 'warning', 'lu': true, 'date': '2026-07-02 14:20', 'icon': Icons.warning},
    {'id': 5, 'message': 'Nouveau compte créé: 6566', 'type': 'info', 'lu': true, 'date': '2026-07-02 11:00', 'icon': Icons.account_balance},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final transactionProvider = context.read<TransactionProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final compteProvider = context.read<CompteProvider>();
    
    await Future.wait([
      transactionProvider.loadTransactions(),
      dashboardProvider.loadDashboard(),
      compteProvider.loadComptes(annee: _selectedAnnee),
    ]);
    
    setState(() {
      _notificationCount = _notifications.where((n) => n['lu'] == false).length;
      // Récupérer les transactions pour le graphique
      _transactionsData = transactionProvider.transactions;
      if (_transactionsData.isEmpty) {
        // Données de démonstration
        _transactionsData = [
          {'mois': 'Juin', 'montant': 45000, 'compte': '6561', 'nom': 'Frais de soins'},
          {'mois': 'Juil', 'montant': 52000, 'compte': '6562', 'nom': 'Frais de transport'},
          {'mois': 'Aout', 'montant': 38000, 'compte': '6563', 'nom': 'Frais de restauration'},
          {'mois': 'Sep', 'montant': 65000, 'compte': '6561', 'nom': 'Frais de soins'},
          {'mois': 'Oct', 'montant': 48000, 'compte': '6562', 'nom': 'Frais de transport'},
          {'mois': 'Nov', 'montant': 72000, 'compte': '6561', 'nom': 'Frais de soins'},
          {'mois': 'Dec', 'montant': 58000, 'compte': '6564', 'nom': 'Frais de formation'},
        ];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final transactionProvider = context.watch<TransactionProvider>();
    final dashboardProvider = context.watch<DashboardProvider>();
    final user = authProvider.user;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    _notificationCount = _notifications.where((n) => n['lu'] == false).length;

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

  // ============================================================
  // MESSAGE DE BIENVENUE PERSONNALISÉ
  // ============================================================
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
            AppColors.vertPrincipal.withOpacity(0.1),
            AppColors.vertPrincipal.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.vertPrincipal.withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.vertPrincipal, AppColors.vertSecondaire],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.waving_hand,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting, ${user?.fullName ?? 'Utilisateur'}',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '👤 $roleMessage • En ligne',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : 12,
                    color: AppColors.vertPrincipal,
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
              border: Border.all(
                color: Colors.green.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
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

  // ============================================================
  // HEADER AVEC MENU HAMBURGER ET NOTIFICATIONS
  // ============================================================
  Widget _buildHeader(BuildContext context, dynamic user, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppColors.vertPrincipal.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.vertPrincipal.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 8,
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
                    color: AppColors.vertPrincipal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.menu, color: AppColors.vertPrincipal, size: 24),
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
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.vertPrincipal,
                  ),
                ),
                Text(
                  'Suivi en temps reel',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.vertPrincipal, AppColors.vertSecondaire],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: AppColors.vertPrincipal.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: isSmallScreen ? 20 : 24,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Icon(
                Icons.person,
                color: Colors.white,
                size: isSmallScreen ? 24 : 28,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showNotifications = !_showNotifications;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _showNotifications 
                        ? AppColors.vertPrincipal 
                        : AppColors.vertPrincipal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.notifications,
                    color: _showNotifications 
                        ? Colors.white 
                        : AppColors.vertPrincipal,
                    size: 22,
                  ),
                ),
              ),
              if (_notificationCount > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      _notificationCount > 9 ? '9+' : '$_notificationCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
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

  // ============================================================
  // STATISTIQUES
  // ============================================================
  Widget _buildStatCards(TransactionProvider transactionProvider, DashboardProvider dashboardProvider, bool isSmallScreen) {
    final totalEngage = transactionProvider.totalEngage > 0 
        ? transactionProvider.totalEngage 
        : dashboardProvider.totalEngage;
    
    final totalLiquide = transactionProvider.totalLiquide > 0 
        ? transactionProvider.totalLiquide 
        : dashboardProvider.totalLiquide;
    
    final totalOperations = transactionProvider.totalOperations > 0 
        ? transactionProvider.totalOperations 
        : dashboardProvider.totalOperations;
    
    final tauxMensuel = transactionProvider.tauxMensuel > 0 
        ? transactionProvider.tauxMensuel 
        : dashboardProvider.tauxMensuel;

    final tauxEngagement = totalEngage > 0 ? ((totalEngage / 1500000) * 100) : 0;
    final tauxLiquidation = totalEngage > 0 ? ((totalLiquide / totalEngage) * 100) : 0;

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
          '${tauxEngagement.toStringAsFixed(1)}%',
          const Color(0xFF0B6E4F),
          Icons.trending_up,
          '+${(tauxEngagement * 0.1).toStringAsFixed(1)}%',
          Colors.green,
          const Color(0xFFE8F5E9),
          subtitle: NumberFormat('#,##0', 'fr_FR').format(totalEngage) + ' Ar engagés',
        ),
        _buildStatCard(
          'Taux de liquidation',
          '${tauxLiquidation.toStringAsFixed(1)}%',
          const Color(0xFF1565C0),
          Icons.payments,
          '+${(tauxLiquidation * 0.08).toStringAsFixed(1)}%',
          Colors.blue,
          const Color(0xFFE3F2FD),
          subtitle: NumberFormat('#,##0', 'fr_FR').format(totalLiquide) + ' Ar liquidés',
        ),
        _buildStatCard(
          'Opérations',
          '$totalOperations',
          const Color(0xFFFF8F00),
          Icons.receipt_long,
          '+${(totalOperations * 0.05).toStringAsFixed(0)}%',
          Colors.orange,
          const Color(0xFFFFF3E0),
          subtitle: 'Transactions approuvées',
        ),
        _buildStatCard(
          "Taux d'exécution",
          '${tauxMensuel.toStringAsFixed(1)}%',
          const Color(0xFF2E7D32),
          Icons.calculate,
          '+${(tauxMensuel * 0.03).toStringAsFixed(1)}%',
          Colors.green,
          const Color(0xFFE8F5E9),
          subtitle: 'Mois en cours',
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
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(variation.contains('+') ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: variationColor),
                    const SizedBox(width: 2),
                    Text(variation, style: TextStyle(fontSize: 10, color: variationColor, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          if (subtitle != null)
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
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
  // FILTRES
  // ============================================================
  Widget _buildFilters(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppColors.vertPrincipal.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.vertPrincipal.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.filter_list, color: AppColors.vertPrincipal, size: 20),
              const SizedBox(width: 8),
              Text(
                'Filtres',
                style: TextStyle(
                  fontSize: isSmallScreen ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.vertPrincipal,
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
        border: Border.all(color: AppColors.vertPrincipal.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: DropdownButton<String>(
        value: value,
        icon: Icon(Icons.arrow_drop_down, color: AppColors.vertPrincipal, size: 18),
        underline: const SizedBox(),
        isDense: true,
        style: TextStyle(
          fontSize: isSmallScreen ? 11 : 13,
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item, style: TextStyle(fontSize: isSmallScreen ? 11 : 13)),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ============================================================
  // GRAPHIQUE - Visualisation des Dépenses
  // ============================================================
  Widget _buildChartSection(bool isSmallScreen) {
    // Utiliser les données réelles des transactions
    final List<Map<String, dynamic>> chartData = _transactionsData.isNotEmpty 
        ? _transactionsData 
        : [
            {'mois': 'Juin', 'montant': 45000, 'compte': '6561', 'nom': 'Frais de soins'},
            {'mois': 'Juil', 'montant': 52000, 'compte': '6562', 'nom': 'Frais de transport'},
            {'mois': 'Aout', 'montant': 38000, 'compte': '6563', 'nom': 'Frais de restauration'},
            {'mois': 'Sep', 'montant': 65000, 'compte': '6561', 'nom': 'Frais de soins'},
            {'mois': 'Oct', 'montant': 48000, 'compte': '6562', 'nom': 'Frais de transport'},
            {'mois': 'Nov', 'montant': 72000, 'compte': '6561', 'nom': 'Frais de soins'},
            {'mois': 'Dec', 'montant': 58000, 'compte': '6564', 'nom': 'Frais de formation'},
          ];
    
    final maxMontant = chartData.fold(0, (max, d) => (d['montant'] as int) > max ? (d['montant'] as int) : max) as int;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, AppColors.vertPrincipal.withOpacity(0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.vertPrincipal.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.bar_chart, color: AppColors.vertPrincipal, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Visualisation des Depenses',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.vertPrincipal, AppColors.vertSecondaire],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.vertPrincipal.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  _selectedPeriode,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: isSmallScreen ? 200 : 250,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: chartData.asMap().entries.map((entry) {
                final index = entry.key;
                final data = entry.value;
                final montant = data['montant'] as int;
                final double hauteur = maxMontant > 0 
                    ? (montant / maxMontant) * (isSmallScreen ? 140 : 180)
                    : 0.0;
                final bool isMax = montant == maxMontant;
                
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (isMax)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.vertPrincipal, AppColors.vertSecondaire],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${NumberFormat('#,##0', 'fr_FR').format(montant)} Ar',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 7 : 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                data['compte'] ?? '',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 5 : 7,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 2),
                      Container(
                        height: hauteur > 5.0 ? hauteur : 5.0,
                        width: isSmallScreen ? 16 : 22,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: isMax 
                                ? [AppColors.vertPrincipal, AppColors.vertSecondaire]
                                : [AppColors.vertPrincipal.withOpacity(0.5), AppColors.vertPrincipal.withOpacity(0.2)],
                          ),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(isSmallScreen ? 3 : 6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data['mois'] as String,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 8 : 10,
                          fontWeight: isMax ? FontWeight.bold : FontWeight.normal,
                          color: isMax ? AppColors.vertPrincipal : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildYAxisLabel('0 Ar'),
              _buildYAxisLabel('20k Ar'),
              _buildYAxisLabel('40k Ar'),
              _buildYAxisLabel('60k Ar'),
              _buildYAxisLabel('80k Ar'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildYAxisLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 9,
        color: AppColors.textSecondary,
      ),
    );
  }

  // ============================================================
  // HISTORIQUE DES TRANSACTIONS
  // ============================================================
  Widget _buildExpenseDetail(bool isSmallScreen) {
    // Utiliser les données réelles des transactions
    final List<Map<String, dynamic>> historyData = _transactionsData.isNotEmpty 
        ? _transactionsData 
        : [
            {'mois': 'Juin', 'montant': 45000, 'compte': '6561', 'nom': 'Frais de soins'},
            {'mois': 'Juil', 'montant': 52000, 'compte': '6562', 'nom': 'Frais de transport'},
            {'mois': 'Aout', 'montant': 38000, 'compte': '6563', 'nom': 'Frais de restauration'},
            {'mois': 'Sep', 'montant': 65000, 'compte': '6561', 'nom': 'Frais de soins'},
            {'mois': 'Oct', 'montant': 48000, 'compte': '6562', 'nom': 'Frais de transport'},
            {'mois': 'Nov', 'montant': 72000, 'compte': '6561', 'nom': 'Frais de soins'},
            {'mois': 'Dec', 'montant': 58000, 'compte': '6564', 'nom': 'Frais de formation'},
          ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, AppColors.vertPrincipal.withOpacity(0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.vertPrincipal.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, color: AppColors.vertPrincipal, size: 22),
              const SizedBox(width: 8),
              Text(
                'Historique des Transactions',
                style: TextStyle(
                  fontSize: isSmallScreen ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: isSmallScreen ? 12 : 20,
              headingRowColor: MaterialStateProperty.resolveWith(
                (states) => AppColors.vertPrincipal.withOpacity(0.08),
              ),
              headingTextStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.vertPrincipal,
                fontSize: 13,
              ),
              dataRowColor: MaterialStateProperty.resolveWith(
                (states) => Colors.white,
              ),
              columns: const [
                DataColumn(label: Text('Mois', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Montant', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Compte', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: historyData.asMap().entries.map((entry) {
                final index = entry.key;
                final data = entry.value;
                final int maxMontant = historyData.fold(0, (max, d) => (d['montant'] as int) > max ? (d['montant'] as int) : max);
                final bool isMax = data['montant'] == maxMontant;
                
                return DataRow(
                  color: MaterialStateProperty.resolveWith(
                    (states) => index % 2 == 0 ? Colors.grey.shade50 : Colors.white,
                  ),
                  cells: [
                    DataCell(Text(data['mois'] as String, style: TextStyle(fontWeight: isMax ? FontWeight.bold : FontWeight.normal, color: isMax ? AppColors.vertPrincipal : AppColors.textPrimary))),
                    DataCell(Text('2025')),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isMax ? AppColors.vertPrincipal.withOpacity(0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${NumberFormat('#,##0', 'fr_FR').format(data['montant'] as int)} Ar',
                          style: TextStyle(
                            fontWeight: isMax ? FontWeight.bold : FontWeight.w600,
                            color: isMax ? AppColors.vertPrincipal : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.vertPrincipal.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          data['compte'] as String ?? '',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.vertPrincipal,
                            fontWeight: FontWeight.w500,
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

  // ============================================================
  // FOOTER AVEC 4 MENUS
  // ============================================================
  Widget _buildCustomFooter(BuildContext context, bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.vertPrincipal,
        unselectedItemColor: Colors.grey.shade400,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: isSmallScreen ? 9 : 11,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: isSmallScreen ? 9 : 11,
        ),
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) {
            // Deja sur le tableau de bord
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const ComptesScreen(),
              ),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const TransactionsScreen(),
              ),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const PerformanceAnalyseScreen(),
              ),
            );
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