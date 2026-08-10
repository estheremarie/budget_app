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

class _PerformanceAnalyseScreenState extends State<PerformanceAnalyseScreen>
    with SingleTickerProviderStateMixin {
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
    'Tous les mois',
    'Janvier',
    'Fevrier',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Aout',
    'Septembre',
    'Octobre',
    'Novembre',
    'Decembre'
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
    setState(() => _isLoading = true);
    try {
      final compteProvider = context.read<CompteProvider>();
      final transactionProvider = context.read<TransactionProvider>();

      await Future.wait<dynamic>([
        compteProvider.loadAnalyseComparative(annee: _selectedAnnee),
        transactionProvider.loadTransactions(),
      ]);

      if (compteProvider.analyseComparative.isNotEmpty) {
        _comptes = compteProvider.analyseComparative;
      } else {
        _comptes = compteProvider.comptes;
      }
      _transactions = transactionProvider.transactions;
    } catch (e) {
      _utiliserDonneesDemo();
    }
    setState(() => _isLoading = false);
  }

  void _utiliserDonneesDemo() {
    _comptes = [
      {
        'num_compte': '6561',
        'nom_compte': 'Frais de soins médicaux',
        'credit_initial': 550000,
        'credit_actuel': 400000,
        'credit_consomme': 150000,
        'total_liquide': 120000,
        'total_engage': 150000,
        'reste_a_liquider': 30000,
        'nb_transactions': 12
      },
      {
        'num_compte': '6562',
        'nom_compte': 'Frais de transport',
        'credit_initial': 700000,
        'credit_actuel': 550000,
        'credit_consomme': 150000,
        'total_liquide': 150000,
        'total_engage': 200000,
        'reste_a_liquider': 50000,
        'nb_transactions': 8
      },
      {
        'num_compte': '6563',
        'nom_compte': 'Frais de restauration',
        'credit_initial': 500000,
        'credit_actuel': 480000,
        'credit_consomme': 20000,
        'total_liquide': 40000,
        'total_engage': 50000,
        'reste_a_liquider': 10000,
        'nb_transactions': 5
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

  double _getCreditInitial(Map<String, dynamic> compte) {
    if (compte.containsKey('credit_initial')) {
      return (compte['credit_initial'] ?? 0).toDouble();
    }
    return 0.0;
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
          setState(() => _footerIndex = index);
          _scaffoldKey.currentState?.closeDrawer();
          if (index == 0) {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const HomeScreen()));
          } else if (index == 1) {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const ComptesScreen()));
          } else if (index == 2) {
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => transactions.TransactionsScreen()));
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
  // HEADER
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
            builder: (context) => GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.orPrincipal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.orPrincipal.withOpacity(0.3)),
                ),
                child: Icon(Icons.menu, color: AppColors.orPrincipal, size: 24),
              ),
            ),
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
                  style: TextStyle(fontSize: 15, color: Colors.white70),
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
          _buildFilterDropdown('Annee', _selectedAnnee, _annees,
              (value) => setState(() => _selectedAnnee = value!), isSmallScreen),
          _buildFilterDropdown('Periode', _selectedPeriode, _periodes,
              (value) => setState(() => _selectedPeriode = value!), isSmallScreen),
          if (_selectedPeriode == 'Mensuel' || _selectedPeriode == 'Trimestriel')
            _buildFilterDropdown('Mois', _selectedMois, _mois,
                (value) => setState(() => _selectedMois = value!), isSmallScreen),
          IconButton(
            onPressed: _chargerDonnees,
            icon: Icon(Icons.refresh, color: AppColors.orPrincipal, size: 24),
            tooltip: 'Rafraichir',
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
            child: Text(
              item,
              style: TextStyle(
                  fontSize: isSmallScreen ? 14 : 16, color: AppColors.orClair),
            ),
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
          // Cartes de synthèse
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildSummaryCard(
                'Total liquidé',
                _formatMontant(totalLiquide),
                Icons.payments,
                AppColors.orPrincipal,
                isSmallScreen,
              ),
              _buildSummaryCard(
                'Nombre de comptes',
                '${_comptes.length}',
                Icons.account_balance,
                AppColors.bluePrincipal,
                isSmallScreen,
              ),
              _buildSummaryCard(
                'Moyenne par compte',
                _formatMontant(
                    _comptes.isNotEmpty ? totalLiquide / _comptes.length : 0),
                Icons.trending_up,
                AppColors.orFonce,
                isSmallScreen,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Graphique en barres horizontales
          Container(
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
                Row(
                  children: [
                    Icon(Icons.insights, color: AppColors.orPrincipal, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Répartition des liquidations',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 18 : 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.bluePrincipal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...comptesTries.map((compte) {
                  final liquide = _getMontantLiquide(compte);
                  final pourcentage = totalLiquide > 0 ? (liquide / totalLiquide) * 100 : 0;
                  final color = _couleurs[comptesTries.indexOf(compte) % _couleurs.length];
                  final numCompte = compte['num_compte']?.toString() ?? 'N/A';
                  final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '$numCompte - $nomCompte',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 13 : 15,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.bluePrincipal,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${pourcentage.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 13 : 15,
                                fontWeight: FontWeight.w600,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pourcentage / 100,
                            backgroundColor: Colors.grey.shade200,
                            color: color,
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Liste détaillée des comptes
          Container(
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
                Row(
                  children: [
                    Icon(Icons.list_alt, color: AppColors.orPrincipal, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Détails par compte',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 18 : 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.bluePrincipal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...comptesTries.map((compte) {
                  final numCompte = compte['num_compte']?.toString() ?? 'N/A';
                  final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
                  final liquide = _getMontantLiquide(compte);
                  final reste = _getResteALiquider(compte);
                  final engage = _getMontantTotal(compte);
                  final nbTrans = compte['nb_transactions'] ?? 0;
                  final color = _couleurs[comptesTries.indexOf(compte) % _couleurs.length];

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.orPrincipal.withOpacity(0.1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$numCompte - $nomCompte',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: isSmallScreen ? 14 : 16,
                                  color: AppColors.bluePrincipal,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Row(
                                children: [
                                  Icon(Icons.trending_up,
                                      size: 14, color: AppColors.orPrincipal),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Engagé: ${_formatMontant(engage)}',
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 12 : 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(Icons.payments,
                                      size: 14, color: Colors.green),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Liquidé: ${_formatMontant(liquide)}',
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 12 : 14,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'Reste à liquider: ${_formatMontant(reste)} · $nbTrans transaction(s)',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 11 : 13,
                                  color: Colors.orange.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                gradient: AppColors.gradientOr,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${(engage > 0 ? (liquide / engage) * 100 : 0).toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.bluePrincipal,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Taux liquidation',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 10 : 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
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
  // PERFORMANCES (CORRIGÉE)
  // ============================================================
  Widget _buildPerformanceContent(bool isSmallScreen) {
    double totalEngage = 0;
    double totalLiquide = 0;
    double totalCreditInitial = 0;
    int totalOperations = 0;

    for (var compte in _comptes) {
      final engage = _getMontantTotal(compte);
      final liquide = _getMontantLiquide(compte);
      final creditInitial = _getCreditInitial(compte);
      totalEngage += engage;
      totalLiquide += liquide;
      totalCreditInitial += creditInitial;
      totalOperations += (compte['nb_transactions'] ?? 0) as int;
    }

    // ✅ CORRECTION : Déclaration explicite en double
    final double tauxEngagementMoyen =
        totalCreditInitial > 0 ? (totalEngage / totalCreditInitial) * 100 : 0.0;
    final double tauxLiquidationMoyen =
        totalEngage > 0 ? (totalLiquide / totalEngage) * 100 : 0.0;
    final double tauxExecutionMoyen =
        totalEngage > 0 ? (totalLiquide / totalEngage) * 100 : 0.0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Indicateurs clés
          GridView.count(
            crossAxisCount: isSmallScreen ? 2 : 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.0,
            children: [
              _buildKpiCard(
                "Taux d'engagement",
                '${tauxEngagementMoyen.toStringAsFixed(1)}%',
                Icons.trending_up,
                AppColors.orPrincipal,
                isSmallScreen,
              ),
              _buildKpiCard(
                'Taux de liquidation',
                '${tauxLiquidationMoyen.toStringAsFixed(1)}%',
                Icons.payments,
                AppColors.bluePrincipal,
                isSmallScreen,
              ),
              _buildKpiCard(
                "Taux d'exécution",
                '${tauxExecutionMoyen.toStringAsFixed(1)}%',
                Icons.calculate,
                AppColors.orFonce,
                isSmallScreen,
              ),
              _buildKpiCard(
                'Total opérations',
                '$totalOperations',
                Icons.receipt_long,
                Colors.green,
                isSmallScreen,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Graphique radial (cercle) pour le taux d'engagement global
          Container(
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildRadialIndicator(
                  'Taux d\'engagement',
                  tauxEngagementMoyen, // ✅ double
                  AppColors.orPrincipal,
                  isSmallScreen,
                ),
                _buildRadialIndicator(
                  'Taux de liquidation',
                  tauxLiquidationMoyen, // ✅ double
                  AppColors.bluePrincipal,
                  isSmallScreen,
                ),
                _buildRadialIndicator(
                  'Taux d\'exécution',
                  tauxExecutionMoyen, // ✅ double
                  AppColors.orFonce,
                  isSmallScreen,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Tableau des comptes
          Container(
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
                Row(
                  children: [
                    Icon(Icons.table_chart,
                        color: AppColors.orPrincipal, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Performance détaillée',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 18 : 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.bluePrincipal,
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
                        (states) => AppColors.orPrincipal.withOpacity(0.15)),
                    headingTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.bluePrincipal,
                      fontSize: 15,
                    ),
                    dataRowColor: MaterialStateProperty.resolveWith(
                        (states) => Colors.white),
                    columns: const [
                      DataColumn(label: Text('Compte')),
                      DataColumn(label: Text('Engagé')),
                      DataColumn(label: Text('Liquidé')),
                      DataColumn(label: Text('Taux')),
                      DataColumn(label: Text('Statut')),
                    ],
                    rows: _comptes.map((compte) {
                      final numCompte =
                          compte['num_compte']?.toString() ?? 'N/A';
                      final nomCompte =
                          compte['nom_compte']?.toString() ?? 'Sans nom';
                      final engage = _getMontantTotal(compte);
                      final liquide = _getMontantLiquide(compte);
                      final taux = engage > 0 ? (liquide / engage) * 100 : 0;
                      final reste = _getResteALiquider(compte);
                      final statusColor = reste <= 0
                          ? Colors.green
                          : (reste < engage * 0.2 ? Colors.orange : Colors.red);

                      return DataRow(cells: [
                        DataCell(Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              numCompte,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.bluePrincipal),
                            ),
                            Text(
                              nomCompte,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        )),
                        DataCell(Text(_formatMontant(engage))),
                        DataCell(Text(_formatMontant(liquide))),
                        DataCell(Text('${taux.toStringAsFixed(1)}%')),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            reste <= 0
                                ? 'Terminé'
                                : 'En cours',
                            style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 12),
                          ),
                        )),
                      ]);
                    }).toList(),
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
  // COMPOSANTS VISUELS
  // ============================================================

  Widget _buildSummaryCard(String label, String value, IconData icon,
      Color color, bool isSmallScreen) {
    return Container(
      width: isSmallScreen ? double.infinity : 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 20 : 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color,
      bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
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
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: isSmallScreen ? 24 : 28),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: isSmallScreen ? 20 : 24,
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
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRadialIndicator(
      String label, double value, Color color, bool isSmallScreen) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: isSmallScreen ? 70 : 90,
              width: isSmallScreen ? 70 : 90,
              child: CircularProgressIndicator(
                value: value / 100,
                backgroundColor: Colors.grey.shade200,
                color: color,
                strokeWidth: isSmallScreen ? 8 : 10,
              ),
            ),
            Text(
              '${value.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 11 : 13,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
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
          setState(() => _footerIndex = index);
          if (index == 0) {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const HomeScreen()));
          } else if (index == 1) {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const ComptesScreen()));
          } else if (index == 2) {
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => transactions.TransactionsScreen()));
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