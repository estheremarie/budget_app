// lib/screens/performance_analyse_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/compte_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/constants.dart';
import '../widgets/sidebar.dart';
import 'home_screen.dart';
import 'comptes_screen.dart';
// ✅ Utiliser un import préfixé pour éviter les conflits
import 'transactions_screen.dart' as transactions;

class PerformanceAnalyseScreen extends StatefulWidget {
  const PerformanceAnalyseScreen({super.key});

  @override
  State<PerformanceAnalyseScreen> createState() => _PerformanceAnalyseScreenState();
}

class _PerformanceAnalyseScreenState extends State<PerformanceAnalyseScreen> with SingleTickerProviderStateMixin {
 // ============================================================
  // VARIABLES DE FILTRES
  // ============================================================
  String _selectedAnnee = '2026';
  String _selectedPeriode = 'Annuel';
  String _selectedMois = 'Tous les mois';
  bool _isLoading = true;
  int _footerIndex = 3;
  int _selectedTabIndex = 0;
  
  late TabController _tabController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  final List<String> _annees = ['2024', '2025', '2026'];
  final List<String> _periodes = ['Mensuel', 'Trimestriel', 'Annuel'];
  final List<String> _mois = [
    'Tous les mois', 'Janvier', 'Fevrier', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Aout', 'Septembre', 'Octobre', 'Novembre', 'Decembre'
  ];

  // ============================================================
  // DONNEES
  // ============================================================
  List<Map<String, dynamic>> _comptes = [];
  List<Map<String, dynamic>> _transactions = [];
  
  final List<Color> _couleurs = [
    const Color(0xFF4285F4),
    const Color(0xFF34A853),
    const Color(0xFFFBBC05),
    const Color(0xFFEA4335),
    const Color(0xFF9C27B0),
    const Color(0xFF00BCD4),
    const Color(0xFFFF6D00),
    const Color(0xFFE91E63),
    const Color(0xFF3F51B5),
    const Color(0xFF8BC34A),
  ];

  // ============================================================
  // CYCLE DE VIE
  // ============================================================
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chargerDonnees();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ============================================================
  // CHARGEMENT DES DONNEES
  // ============================================================
  Future<void> _chargerDonnees() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final compteProvider = context.read<CompteProvider>();
      final transactionProvider = context.read<TransactionProvider>();
      
      await Future.wait<dynamic>([
        compteProvider.loadComptes(annee: _selectedAnnee),
        transactionProvider.loadTransactions(),
      ]);
      
      _comptes = compteProvider.comptes;
      _transactions = transactionProvider.transactions;

    } catch (e) {
      print('Erreur lors du chargement des donnees: $e');
      _utiliserDonneesDemo();
    }

    setState(() {
      _isLoading = false;
    });
  }

  // ============================================================
  // DONNEES DE DEMONSTRATION
  // ============================================================
  void _utiliserDonneesDemo() {
    _comptes = [
      {
        'num_compte': '6561', 
        'nom_compte': 'Frais de soins medicaux', 
        'montants': <double>[1200, 1500, 800, 2000, 1800, 900, 2100, 1600, 1300, 1700, 1400, 1900],
        'montant_total': 175000,
        'credit_initial': 500000,
        'credit_actuel': 325000,
        'credit_consomme': 175000
      },
      {
        'num_compte': '6562', 
        'nom_compte': 'Frais de transport', 
        'montants': <double>[800, 600, 1000, 700, 900, 1100, 500, 1200, 800, 600, 1000, 900],
        'montant_total': 130000,
        'credit_initial': 650000,
        'credit_actuel': 520000,
        'credit_consomme': 130000
      },
      {
        'num_compte': '6563', 
        'nom_compte': 'Frais de restauration', 
        'montants': <double>[400, 300, 500, 200, 600, 700, 300, 400, 500, 200, 600, 800],
        'montant_total': 0,
        'credit_initial': 450000,
        'credit_actuel': 450000,
        'credit_consomme': 0
      },
      {
        'num_compte': '6564', 
        'nom_compte': 'Frais de formation', 
        'montants': <double>[1500, 1200, 1800, 900, 2000, 1600, 1400, 1700, 1300, 1900, 1500, 1100],
        'montant_total': 30000,
        'credit_initial': 380000,
        'credit_actuel': 350000,
        'credit_consomme': 30000
      },
      {
        'num_compte': '6565', 
        'nom_compte': "Frais d'infrastructure", 
        'montants': <double>[600, 700, 500, 800, 400, 900, 600, 500, 700, 800, 600, 900],
        'montant_total': 190000,
        'credit_initial': 750000,
        'credit_actuel': 560000,
        'credit_consomme': 190000
      },
    ];
  }

  // ============================================================
  // METHODES DE CALCUL
  // ============================================================
  double _getMontantTotal(Map<String, dynamic> compte) {
    if (compte.containsKey('montant_total')) {
      return (compte['montant_total'] ?? 0).toDouble();
    }
    if (compte.containsKey('credit_consomme')) {
      return (compte['credit_consomme'] ?? 0).toDouble();
    }
    if (compte.containsKey('montants')) {
      final montants = compte['montants'] as List<dynamic>;
      if (montants.isNotEmpty) {
        return montants.fold(0.0, (sum, e) => sum + (e ?? 0).toDouble());
      }
    }
    return 0.0;
  }

  double _getMontantMoyen(Map<String, dynamic> compte) {
    final total = _getMontantTotal(compte);
    final montants = compte.containsKey('montants') 
        ? (compte['montants'] as List<dynamic>).length 
        : 12;
    return montants > 0 ? total / montants : 0;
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

  List<Map<String, dynamic>> _getComptesTries() {
    final comptesCopy = List<Map<String, dynamic>>.from(_comptes);
    comptesCopy.sort((a, b) => _getMontantTotal(b).compareTo(_getMontantTotal(a)));
    return comptesCopy;
  }

  // ============================================================
  // FORMATAGE
  // ============================================================
  String _formatMontant(double montant) {
    if (montant >= 1000000) {
      return '${(montant / 1000000).toStringAsFixed(1)}M Ar';
    } else if (montant >= 1000) {
      return '${NumberFormat('#,##0', 'fr_FR').format(montant)} Ar';
    } else {
      return '${montant.toStringAsFixed(0)} Ar';
    }
  }

  String _formatMontantCourt(double montant) {
    if (montant >= 1000000) {
      return '${(montant / 1000000).toStringAsFixed(1)}M';
    } else if (montant >= 1000) {
      return '${(montant / 1000).toStringAsFixed(0)}k';
    } else {
      return montant.toStringAsFixed(0);
    }
  }

  // ============================================================
  // BUILD PRINCIPAL
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: Sidebar(
        selectedIndex: _footerIndex,
        onItemTap: (index) {
          setState(() {
            _footerIndex = index;
          });
          _scaffoldKey.currentState?.closeDrawer();
          
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const ComptesScreen(),
              ),
            );
          } else if (index == 2) {
            // ✅ Utiliser le préfixe
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => transactions.TransactionsScreen(),
              ),
            );
          }
        },
      ),
      body: Column(
        children: [
          _buildHeader(context, user, isSmallScreen),
          _buildFilters(isSmallScreen),
          _buildTabBar(isSmallScreen),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.vertPrincipal,
                    ),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildAnalyseComparativeContent(isSmallScreen),
                      _buildPerformanceContent(isSmallScreen),
                    ],
                  ),
          ),
          _buildCustomFooter(context, isSmallScreen),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER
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
                  child: Icon(Icons.menu, color: AppColors.vertPrincipal, size: 22),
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
                  'Analyse & Performance',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.vertPrincipal,
                  ),
                ),
                Text(
                  'Suivi des performances des comptes',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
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
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.white,
                  child: Text(
                    user?.fullName?.isNotEmpty == true 
                        ? user!.fullName[0].toUpperCase() 
                        : 'U',
                    style: TextStyle(
                      color: AppColors.vertPrincipal,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user?.fullName ?? 'Utilisateur',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 11 : 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.greenAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'En ligne',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 8 : 10,
                            color: Colors.greenAccent.shade200,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.vertPrincipal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.notifications_outlined, color: AppColors.vertPrincipal, size: 22),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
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
  // FILTRES
  // ============================================================
  Widget _buildFilters(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          _buildFilterDropdown('Annee', _selectedAnnee, _annees, (value) => setState(() => _selectedAnnee = value!), isSmallScreen),
          _buildFilterDropdown('Periode', _selectedPeriode, _periodes, (value) => setState(() => _selectedPeriode = value!), isSmallScreen),
          if (_selectedPeriode == 'Mensuel' || _selectedPeriode == 'Trimestriel')
            _buildFilterDropdown('Mois', _selectedMois, _mois, (value) => setState(() => _selectedMois = value!), isSmallScreen),
          IconButton(
            onPressed: _chargerDonnees,
            icon: const Icon(Icons.refresh, color: AppColors.vertPrincipal),
            tooltip: 'Rafraichir',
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
  // TAB BAR
  // ============================================================
  Widget _buildTabBar(bool isSmallScreen) {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        indicatorColor: AppColors.vertPrincipal,
        indicatorWeight: 3,
        labelColor: AppColors.vertPrincipal,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: isSmallScreen ? 13 : 15,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: isSmallScreen ? 12 : 14,
        ),
        tabs: const [
          Tab(text: 'Analyse Comparative'),
          Tab(text: 'Performances'),
        ],
      ),
    );
  }

  // ============================================================
  // ANALYSE COMPARATIVE
  // ============================================================
  Widget _buildAnalyseComparativeContent(bool isSmallScreen) {
    final comptesTries = _getComptesTries();
    final totalGeneral = _comptes.fold(0.0, (sum, c) => sum + _getMontantTotal(c));
    final maxMontant = comptesTries.isNotEmpty ? _getMontantTotal(comptesTries[0]) : 1.0;
    final maxEchelle = maxMontant > 1200000 ? maxMontant * 1.15 : 1200000.0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatMini(
                        'Total general',
                        _formatMontant(totalGeneral),
                        Icons.attach_money,
                        Colors.blue,
                      ),
                      _buildStatMini(
                        'Nombre de comptes',
                        '${_comptes.length}',
                        Icons.account_balance,
                        Colors.green,
                      ),
                      _buildStatMini(
                        'Moyenne par compte',
                        _formatMontant(_comptes.isNotEmpty ? totalGeneral / _comptes.length : 0),
                        Icons.trending_up,
                        Colors.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Analyse Comparative des Comptes',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...comptesTries.map((compte) {
            final numCompte = compte['num_compte']?.toString() ?? 'N/A';
            final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
            final total = _getMontantTotal(compte);
            final pourcentage = totalGeneral > 0 ? (total / totalGeneral) * 100 : 0;
            final color = _couleurs[comptesTries.indexOf(compte) % _couleurs.length];
            
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: color,
                          radius: 20,
                          child: Text(
                            numCompte,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nomCompte,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${pourcentage.toStringAsFixed(1)}% du total',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _formatMontant(total),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: totalGeneral > 0 ? total / totalGeneral : 0,
                        backgroundColor: Colors.grey.shade200,
                        color: color,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildStatMini(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  // ============================================================
  // PERFORMANCES
  // ============================================================
  Widget _buildPerformanceContent(bool isSmallScreen) {
    double totalEngage = 0;
    double totalLiquide = 0;
    double totalCreditInitial = 0;
    int totalOperations = 0;

    for (var compte in _comptes) {
      final engage = _getMontantTotal(compte);
      final creditInitial = _toDouble(compte['credit_initial']);
      totalEngage += engage;
      totalLiquide += _toDouble(compte['credit_consomme']);
      totalCreditInitial += creditInitial;
      totalOperations += 1;
    }

    final tauxEngagementMoyen = totalCreditInitial > 0 ? (totalEngage / totalCreditInitial) * 100 : 0;
    final tauxLiquidationMoyen = totalEngage > 0 ? (totalLiquide / totalEngage) * 100 : 0;
    final tauxExecutionMoyen = totalEngage > 0 ? (totalLiquide / totalEngage) * 100 : 0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              'Performance des Comptes',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: isSmallScreen ? 2 : 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.2,
            children: [
              _buildIndicateurCard(
                "Taux d'engagement",
                '${tauxEngagementMoyen.toStringAsFixed(1)}%',
                Icons.trending_up,
                Colors.blue,
                isSmallScreen,
              ),
              _buildIndicateurCard(
                'Taux de liquidation',
                '${tauxLiquidationMoyen.toStringAsFixed(1)}%',
                Icons.payments,
                Colors.green,
                isSmallScreen,
              ),
              _buildIndicateurCard(
                "Taux d'exécution",
                '${tauxExecutionMoyen.toStringAsFixed(1)}%',
                Icons.calculate,
                Colors.orange,
                isSmallScreen,
              ),
              _buildIndicateurCard(
                'Total operations',
                '$totalOperations',
                Icons.receipt_long,
                Colors.purple,
                isSmallScreen,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Details des comptes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ..._comptes.map((compte) {
                  final numCompte = compte['num_compte']?.toString() ?? 'N/A';
                  final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
                  final total = _getMontantTotal(compte);
                  final creditInitial = _toDouble(compte['credit_initial']);
                  final taux = creditInitial > 0 ? (total / creditInitial) * 100 : 0;
                  final liquide = _toDouble(compte['credit_consomme']);
                  final tauxLiquide = total > 0 ? (liquide / total) * 100 : 0;
                  
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _comptes.indexOf(compte) % 2 == 0 ? Colors.grey.shade50 : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$numCompte',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                              Text(
                                nomCompte,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                '${taux.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                'Engagement',
                                style: TextStyle(
                                  fontSize: 8,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                '${tauxLiquide.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                'Liquidation',
                                style: TextStyle(
                                  fontSize: 8,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _formatMontant(total),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CARTE INDICATEUR
  // ============================================================
  Widget _buildIndicateurCard(
    String title,
    String value,
    IconData icon,
    Color color,
    bool isSmallScreen,
  ) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: color,
              size: isSmallScreen ? 16 : 20,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: isSmallScreen ? 8 : 10,
              color: AppColors.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FOOTER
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
        currentIndex: _footerIndex,
        onTap: (index) {
          setState(() {
            _footerIndex = index;
          });
          
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const HomeScreen(),
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const ComptesScreen(),
              ),
            );
          } else if (index == 2) {
            // ✅ Utiliser le préfixe
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => transactions.TransactionsScreen(),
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