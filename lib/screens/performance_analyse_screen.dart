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
  
  final List<String> _annees = ['2026'];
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
    AppColors.orPrincipal,
    AppColors.bluePrincipal,
    const Color(0xFF34A853),
    const Color(0xFFEA4335),
    const Color(0xFF9C27B0),
    const Color(0xFF00BCD4),
    const Color(0xFFFF6D00),
    const Color(0xFFE91E63),
    AppColors.orFonce,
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
        compteProvider.loadAnalyseComparative(annee: _selectedAnnee),
        transactionProvider.loadTransactions(),
      ]);
      
      if (compteProvider.analyseComparative.isNotEmpty) {
        _comptes = compteProvider.analyseComparative;
        print('✅ ${_comptes.length} comptes chargés depuis l\'analyse comparative');
      } else {
        _comptes = compteProvider.comptes;
      }
      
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
        'num_compte': '', 
        'nom_compte': '', 
        'credit_initial': '',
        'credit_actuel': '' ,
        'credit_consomme': '',
        'total_liquide': '',
        'total_engage': '',
        'reste_a_liquider': '',
        'nb_transactions': ''
      },
      {
        'num_compte': '', 
        'nom_compte': '', 
        'credit_initial': '',
        'credit_actuel': '',
        'credit_consomme': '',
        'total_liquide': '',
        'total_engage': '',
        'reste_a_liquider': '',
        'nb_transactions': ''
      },
      {
        'num_compte': '', 
        'nom_compte': '', 
        'credit_initial': '',
        'credit_actuel': '',
        'credit_consomme': '',
        'total_liquide': '',
        'total_engage': '',
        'reste_a_liquider': '',
        'nb_transactions': ''
      },
    ];
  }

  // ============================================================
  // METHODES DE CALCUL
  // ============================================================
  double _getMontantTotal(Map<String, dynamic> compte) {
    if (compte.containsKey('total_engage')) {
      return (compte['total_engage'] ?? 0).toDouble();
    }
    if (compte.containsKey('credit_consomme')) {
      return (compte['credit_consomme'] ?? 0).toDouble();
    }
    if (compte.containsKey('montant_total')) {
      return (compte['montant_total'] ?? 0).toDouble();
    }
    return 0.0;
  }

  double _getMontantMoyen(Map<String, dynamic> compte) {
    final total = _getMontantTotal(compte);
    final montants = compte.containsKey('nb_transactions') 
        ? (compte['nb_transactions'] as int) 
        : 1;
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

  double _getMontantLiquide(Map<String, dynamic> compte) {
    if (compte.containsKey('total_liquide')) {
      return (compte['total_liquide'] ?? 0).toDouble();
    }
    if (compte.containsKey('credit_consomme')) {
      return (compte['credit_consomme'] ?? 0).toDouble();
    }
    if (compte.containsKey('montant_liquider')) {
      return (compte['montant_liquider'] ?? 0).toDouble();
    }
    return 0.0;
  }

  double _getResteALiquider(Map<String, dynamic> compte) {
    if (compte.containsKey('reste_a_liquider')) {
      return (compte['reste_a_liquider'] ?? 0).toDouble();
    }
    if (compte.containsKey('credit_actuel')) {
      return (compte['credit_actuel'] ?? 0).toDouble();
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
                      color: AppColors.orPrincipal,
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
  // HEADER - MODIFIÉ : BADGE ROUGE SUPPRIMÉ
  // ============================================================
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
                  'Analyse & Performance',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.orClair,
                  ),
                ),
                Text(
                  'Suivi des performances des comptes',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: AppColors.gradientOr,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [AppColors.shadowOr],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.bluePrincipal,
                  child: Text(
                    user?.fullName?.isNotEmpty == true 
                        ? user!.fullName[0].toUpperCase() 
                        : 'U',
                    style: const TextStyle(
                      color: AppColors.orPrincipal,
                      fontSize: 16,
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
                        fontSize: isSmallScreen ? 13 : 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.bluePrincipal,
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
                            fontSize: isSmallScreen ? 10 : 12,
                            color: AppColors.bluePrincipal.withOpacity(0.7),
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
          // ✅ ICÔNE NOTIFICATIONS SANS BADGE ROUGE
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.orPrincipal.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.orPrincipal.withOpacity(0.3)),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: AppColors.orPrincipal,
              size: 24,
            ),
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
      decoration: BoxDecoration(
        color: AppColors.blueFonce,
        border: Border(
          bottom: BorderSide(
            color: AppColors.orPrincipal.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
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
            icon: Icon(Icons.refresh, color: AppColors.orPrincipal, size: 24),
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
        border: Border.all(color: AppColors.orPrincipal.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
        color: AppColors.bluePrincipal,
      ),
      child: DropdownButton<String>(
        value: value,
        icon: Icon(Icons.arrow_drop_down, color: AppColors.orPrincipal, size: 20),
        underline: const SizedBox(),
        isDense: true,
        style: TextStyle(
          fontSize: isSmallScreen ? 14 : 16,
          color: AppColors.orClair,
          fontWeight: FontWeight.w500,
        ),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item, style: TextStyle(fontSize: isSmallScreen ? 14 : 16, color: AppColors.orClair)),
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
      color: AppColors.bluePrincipal,
      child: TabBar(
        controller: _tabController,
        indicatorColor: AppColors.orPrincipal,
        indicatorWeight: 3,
        labelColor: AppColors.orPrincipal,
        unselectedLabelColor: Colors.white54,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: isSmallScreen ? 15 : 17,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: isSmallScreen ? 14 : 16,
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
    
    double totalLiquide = 0;
    for (var compte in _comptes) {
      totalLiquide += _getMontantLiquide(compte);
    }
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.orPrincipal.withOpacity(0.15),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatMini(
                      'Total liquidé',
                      _formatMontant(totalLiquide),
                      Icons.payments,
                      AppColors.orPrincipal,
                    ),
                    _buildStatMini(
                      'Nombre de comptes',
                      '${_comptes.length}',
                      Icons.account_balance,
                      AppColors.bluePrincipal,
                    ),
                    _buildStatMini(
                      'Moyenne par compte',
                      _formatMontant(_comptes.isNotEmpty ? totalLiquide / _comptes.length : 0),
                      Icons.trending_up,
                      AppColors.orFonce,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Analyse Comparative des Comptes',
              style: TextStyle(
                fontSize: isSmallScreen ? 20 : 22,
                fontWeight: FontWeight.bold,
                color: AppColors.bluePrincipal,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...comptesTries.map((compte) {
            final numCompte = compte['num_compte']?.toString() ?? 'N/A';
            final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
            
            final liquide = _getMontantLiquide(compte);
            final tauxLiquidation = totalLiquide > 0 ? (liquide / totalLiquide) * 100 : 0;
            final resteALiquider = _getResteALiquider(compte);
            final nbTransactions = compte['nb_transactions'] ?? 0;
            
            final color = _couleurs[comptesTries.indexOf(compte) % _couleurs.length];
            
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.orPrincipal.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: color,
                            radius: 22,
                            child: Text(
                              numCompte,
                              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nomCompte,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                    color: AppColors.bluePrincipal,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Taux de liquidation: ${tauxLiquidation.toStringAsFixed(1)}%',
                                  style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
                                ),
                                Text(
                                  '${nbTransactions} transaction(s)',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary.withOpacity(0.7)),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _formatMontant(liquide),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                  color: color,
                                ),
                              ),
                              Text(
                                'Reste: ${_formatMontant(resteALiquider)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: totalLiquide > 0 ? liquide / totalLiquide : 0,
                          backgroundColor: Colors.grey.shade200,
                          color: color,
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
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
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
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
      final liquide = _getMontantLiquide(compte);
      final creditInitial = _toDouble(compte['credit_initial']);
      totalEngage += engage;
      totalLiquide += liquide;
      totalCreditInitial += creditInitial;
      totalOperations += (compte['nb_transactions'] ?? 0) as int;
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
                fontSize: isSmallScreen ? 20 : 22,
                fontWeight: FontWeight.bold,
                color: AppColors.bluePrincipal,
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
                AppColors.orPrincipal,
                isSmallScreen,
              ),
              _buildIndicateurCard(
                'Taux de liquidation',
                '${tauxLiquidationMoyen.toStringAsFixed(1)}%',
                Icons.payments,
                AppColors.bluePrincipal,
                isSmallScreen,
              ),
              _buildIndicateurCard(
                "Taux d'exécution",
                '${tauxExecutionMoyen.toStringAsFixed(1)}%',
                Icons.calculate,
                AppColors.orFonce,
                isSmallScreen,
              ),
              _buildIndicateurCard(
                'Total operations',
                '$totalOperations',
                Icons.receipt_long,
                Colors.green,
                isSmallScreen,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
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
              children: [
                Row(
                  children: [
                    Icon(Icons.list_alt, color: AppColors.orPrincipal, size: 22),
                    const SizedBox(width: 8),
                    const Text(
                      'Details des comptes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.bluePrincipal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ..._comptes.map((compte) {
                  final numCompte = compte['num_compte']?.toString() ?? 'N/A';
                  final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
                  final total = _getMontantTotal(compte);
                  final creditInitial = _toDouble(compte['credit_initial']);
                  final taux = creditInitial > 0 ? (total / creditInitial) * 100 : 0;
                  final liquide = _getMontantLiquide(compte);
                  final tauxLiquide = total > 0 ? (liquide / total) * 100 : 0;
                  final resteALiquider = _getResteALiquider(compte);
                  final nbTransactions = compte['nb_transactions'] ?? 0;
                  
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _comptes.indexOf(compte) % 2 == 0 
                          ? AppColors.orPrincipal.withOpacity(0.05) 
                          : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.orPrincipal.withOpacity(0.1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  gradient: AppColors.gradientOr,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '$numCompte',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: AppColors.bluePrincipal,
                                  ),
                                ),
                              ),
                              Text(
                                nomCompte,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '$nbTransactions transaction(s)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary.withOpacity(0.7),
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
                                '${taux.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.orPrincipal,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'Engagement',
                                style: TextStyle(
                                  fontSize: 11,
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
                                  color: AppColors.bluePrincipal,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'Liquidation',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _formatMontant(total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: AppColors.bluePrincipal,
                                ),
                              ),
                              Text(
                                'Reste: ${_formatMontant(resteALiquider)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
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

  Widget _buildIndicateurCard(
    String title,
    String value,
    IconData icon,
    Color color,
    bool isSmallScreen,
  ) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 10 : 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: color,
              size: isSmallScreen ? 20 : 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: isSmallScreen ? 11 : 13,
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