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
import 'transactions_screen.dart';

class PerformanceAnalyseScreen extends StatefulWidget {
  const PerformanceAnalyseScreen({super.key});

  @override
  State<PerformanceAnalyseScreen> createState() => _PerformanceAnalyseScreenState();
}

class _PerformanceAnalyseScreenState extends State<PerformanceAnalyseScreen> with SingleTickerProviderStateMixin {
  // ============================================================
  // VARIABLES DE FILTRES
  // ============================================================
  String _selectedAnnee = '2025';
  String _selectedPeriode = 'Annuel';
  String _selectedMois = 'Tous les mois';
  bool _isLoading = false;
  int _footerIndex = 3;
  int _selectedTabIndex = 0;
  
  late TabController _tabController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  final List<String> _annees = ['2022', '2023', '2024', '2025', '2026'];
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
    Color(0xFF4285F4), // Bleu Google
    Color(0xFF34A853), // Vert
    Color(0xFFFBBC05), // Jaune
    Color(0xFFEA4335), // Rouge
    Color(0xFF9C27B0), // Violet
    Color(0xFF00BCD4), // Cyan
    Color(0xFFFF6D00), // Orange
    Color(0xFFE91E63), // Rose
    Color(0xFF3F51B5), // Indigo
    Color(0xFF8BC34A), // Vert clair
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
    _chargerDonnees();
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
      
      await Future.wait([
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

  double _getResteALiquider(Map<String, dynamic> compte) {
    final total = _getMontantTotal(compte);
    final creditInitial = _toDouble(compte['credit_initial']);
    return creditInitial - total;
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
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const TransactionsScreen(),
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
  // ANALYSE COMPARATIVE - HISTOGRAMME AMELIORE
  // ============================================================
  Widget _buildAnalyseComparativeContent(bool isSmallScreen) {
    final comptesTries = _getComptesTries();
    final totalGeneral = _comptes.fold(0.0, (sum, c) => sum + _getMontantTotal(c));
    final maxMontant = comptesTries.isNotEmpty ? _getMontantTotal(comptesTries[0]) : 1.0;
    
    // ✅ Échelle adaptée avec des valeurs plus lisibles
    final maxEchelle = maxMontant > 1200000 ? maxMontant * 1.15 : 1200000.0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sous-titre
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.vertPrincipal.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bar_chart, color: AppColors.vertPrincipal, size: 18),
                const SizedBox(width: 8),
                Text(
                  '📊 Montants retires par compte',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.vertPrincipal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // ✅ GRAPHIQUE AMELIORE
          Container(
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
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre du graphique
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.vertPrincipal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.show_chart, color: AppColors.vertPrincipal, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Montants retires par compte',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Annee: $_selectedAnnee • Periode: $_selectedPeriode',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // ✅ Échelle du graphique
                _buildEchelleGraphique(isSmallScreen, maxEchelle),
                const SizedBox(height: 8),
                
                // ✅ Histogramme
                SizedBox(
                  height: isSmallScreen ? 220 : 300,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: comptesTries.asMap().entries.map((entry) {
                      final index = entry.key;
                      final compte = entry.value;
                      final montant = _getMontantTotal(compte);
                      final hauteur = maxEchelle > 0 ? (montant / maxEchelle) * (isSmallScreen ? 170 : 250) : 0.0;
                      final color = _couleurs[index % _couleurs.length];
                      final hauteurFinale = hauteur > 8 ? hauteur : 8.0;
                      final isMax = montant == comptesTries.first['montant_total'];

                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // ✅ Étiquette du montant
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                color: isMax ? AppColors.vertPrincipal : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _formatMontantCourt(montant),
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 8 : 10,
                                  fontWeight: isMax ? FontWeight.bold : FontWeight.w600,
                                  color: isMax ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            
                            // ✅ Barre avec dégradé
                            Container(
                              height: hauteurFinale,
                              width: isSmallScreen ? 22 : 36,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    color,
                                    color.withOpacity(0.7),
                                    color.withOpacity(0.4),
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(isSmallScreen ? 6 : 10),
                                  bottom: const Radius.circular(2),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withOpacity(0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            
                            // ✅ Numéro du compte
                            Text(
                              compte['num_compte']?.toString() ?? 'N/A',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 9 : 11,
                                fontWeight: isMax ? FontWeight.bold : FontWeight.w600,
                                color: isMax ? AppColors.vertPrincipal : AppColors.textPrimary,
                              ),
                            ),
                            
                            // ✅ Nom du compte (tronqué si trop long)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: Text(
                                (compte['nom_compte'] ?? '').length > 12 
                                    ? '${(compte['nom_compte'] ?? '').substring(0, 12)}...' 
                                    : (compte['nom_compte'] ?? ''),
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 7 : 9,
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                
                // ✅ Légende avec couleurs
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: comptesTries.asMap().entries.map((entry) {
                    final index = entry.key;
                    final compte = entry.value;
                    final color = _couleurs[index % _couleurs.length];
                    final montant = _getMontantTotal(compte);
                    final part = totalGeneral > 0 ? (montant / totalGeneral) * 100 : 0;

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withOpacity(0.2), width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(3),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${compte['num_compte']}',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 10 : 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${part.toStringAsFixed(1)}%)',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 9 : 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // ✅ Camembert
          Container(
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
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.vertPrincipal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.pie_chart, color: AppColors.vertPrincipal, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Repartition des depenses par compte',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 14 : 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: isSmallScreen ? 180 : 220,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: _buildPieChart(comptesTries, totalGeneral, isSmallScreen),
                      ),
                      Expanded(
                        flex: 1,
                        child: _buildPieLegend(comptesTries, totalGeneral, isSmallScreen),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ NOUVELLE ÉCHELLE DU GRAPHIQUE AVEC VALEURS FIXES
  Widget _buildEchelleGraphique(bool isSmallScreen, double maxMontant) {
    // ✅ Échelle simplifiée avec des valeurs claires
    final List<double> valeurs = [0, 200000, 400000, 600000, 800000, 1000000, 1200000];
    
    // ✅ Formater les valeurs pour l'échelle
    List<String> labels = [];
    for (var valeur in valeurs) {
      if (valeur >= 1000000) {
        labels.add('${(valeur / 1000000).toStringAsFixed(1)}M');
      } else if (valeur >= 1000) {
        labels.add('${(valeur / 1000).toStringAsFixed(0)}k');
      } else {
        labels.add(valeur.toStringAsFixed(0));
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: isSmallScreen ? 30 : 45,
            child: Text(
              labels.first,
              style: TextStyle(
                fontSize: isSmallScreen ? 8 : 10,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 10,
                  child: Container(
                    height: 1.5,
                    color: AppColors.border.withOpacity(0.5),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: valeurs.asMap().entries.map((entry) {
                    final index = entry.key;
                    final isFirst = index == 0;
                    final isLast = index == valeurs.length - 1;

                    return Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: isFirst || isLast ? 8 : 5,
                            width: 1.5,
                            color: AppColors.border.withOpacity(isFirst || isLast ? 0.8 : 0.4),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            labels[index],
                            style: TextStyle(
                              fontSize: isSmallScreen ? 6 : 8,
                              color: AppColors.textSecondary,
                              fontWeight: isFirst || isLast ? FontWeight.w600 : FontWeight.w400,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Pie Chart
  Widget _buildPieChart(List<Map<String, dynamic>> comptes, double totalGeneral, bool isSmallScreen) {
    return CustomPaint(
      painter: PieChartPainter(comptes, totalGeneral, _couleurs),
      size: Size(isSmallScreen ? 120 : 160, isSmallScreen ? 120 : 160),
    );
  }

  Widget _buildPieLegend(List<Map<String, dynamic>> comptes, double totalGeneral, bool isSmallScreen) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: comptes.asMap().entries.map((entry) {
        final index = entry.key;
        final compte = entry.value;
        final total = _getMontantTotal(compte);
        final part = totalGeneral > 0 ? (total / totalGeneral) * 100 : 0;
        final color = _couleurs[index % _couleurs.length];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${compte['num_compte']}',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 11 : 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${part.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 9 : 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // PERFORMANCES
  // ============================================================
  Widget _buildPerformanceContent(bool isSmallScreen) {
    // Calcul des indicateurs
    double totalEngage = 0;
    double totalLiquide = 0;
    double totalReste = 0;
    double totalCreditInitial = 0;
    int totalOperations = 0;

    for (var compte in _comptes) {
      final engage = _getMontantTotal(compte);
      final liquide = _toDouble(compte['credit_consomme']);
      final creditInitial = _toDouble(compte['credit_initial']);
      final reste = creditInitial - engage;
      
      totalEngage += engage;
      totalLiquide += liquide;
      totalReste += reste;
      totalCreditInitial += creditInitial;
      totalOperations += 1;
    }

    final tauxEngagementMoyen = totalCreditInitial > 0 ? (totalEngage / totalCreditInitial) * 100 : 0;
    final tauxLiquidationMoyen = totalEngage > 0 ? (totalLiquide / totalEngage) * 100 : 0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '📈 Performance des Comptes',
              style: TextStyle(
                fontSize: isSmallScreen ? 14 : 16,
                fontWeight: FontWeight.w600,
                color: Colors.blue.shade700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Analyse les taux d\'engagement, liquidation, execution',
            style: TextStyle(
              fontSize: isSmallScreen ? 11 : 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          
          // 3 Cartes indicateurs
          Row(
            children: [
              _buildIndicateurCard(
                'Taux d\'engagement',
                '${tauxEngagementMoyen.toStringAsFixed(1)}%',
                Icons.trending_up,
                Colors.blue,
                isSmallScreen,
              ),
              const SizedBox(width: 8),
              _buildIndicateurCard(
                'Taux de liquidation',
                '${tauxLiquidationMoyen.toStringAsFixed(1)}%',
                Icons.payments,
                Colors.green,
                isSmallScreen,
              ),
              const SizedBox(width: 8),
              _buildIndicateurCard(
                'Reste Total',
                _formatMontant(totalReste),
                Icons.account_balance,
                Colors.orange,
                isSmallScreen,
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Tableau des performances
          Container(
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
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.table_chart, color: AppColors.vertPrincipal, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Tableau de Performance',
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
                    columnSpacing: isSmallScreen ? 8 : 16,
                    headingRowColor: MaterialStateProperty.resolveWith(
                      (states) => AppColors.vertPrincipal.withOpacity(0.1),
                    ),
                    headingTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.vertPrincipal,
                      fontSize: 12,
                    ),
                    columns: const [
                      DataColumn(label: Text('COMPTE', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('ENGAGEMENT', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('LIQUIDATION', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('RESTE (ANNE)', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: _comptes.asMap().entries.map((entry) {
                      final index = entry.key;
                      final compte = entry.value;
                      final numCompte = compte['num_compte']?.toString() ?? 'N/A';
                      final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
                      final total = _getMontantTotal(compte);
                      final creditInitial = _toDouble(compte['credit_initial']);
                      final tauxEngagement = creditInitial > 0 ? (total / creditInitial) * 100 : 0;
                      final tauxLiquidation = total > 0 ? (_toDouble(compte['credit_consomme']) / total) * 100 : 0;
                      final reste = creditInitial - total;

                      return DataRow(
                        color: MaterialStateProperty.resolveWith(
                          (states) => index % 2 == 0 ? Colors.grey.shade50 : Colors.white,
                        ),
                        cells: [
                          DataCell(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  numCompte,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  nomCompte,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              '${tauxEngagement.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${tauxLiquidation.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              _formatMontant(reste),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.orange,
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
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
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
          crossAxisAlignment: CrossAxisAlignment.start,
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
            ),
          ],
        ),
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
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const TransactionsScreen(),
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

// ============================================================
// PIE CHART PAINTER
// ============================================================
class PieChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> comptes;
  final double totalGeneral;
  final List<Color> couleurs;

  PieChartPainter(this.comptes, this.totalGeneral, this.couleurs);

  @override
  void paint(Canvas canvas, Size size) {
    double startAngle = -90 * (3.1415926535 / 180);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    for (int i = 0; i < comptes.length; i++) {
      final compte = comptes[i];
      final total = _getMontantTotal(compte);
      final part = totalGeneral > 0 ? total / totalGeneral : 0;
      final sweepAngle = 360 * part * (3.1415926535 / 180);
      final color = couleurs[i % couleurs.length];

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  double _getMontantTotal(Map<String, dynamic> compte) {
    if (compte.containsKey('montant_total')) {
      return (compte['montant_total'] ?? 0).toDouble();
    }
    if (compte.containsKey('credit_consomme')) {
      return (compte['credit_consomme'] ?? 0).toDouble();
    }
    return 0.0;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}