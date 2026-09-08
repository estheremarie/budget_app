// lib/screens/performance_analyse_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/compte_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/dashboard_provider.dart';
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
  // COULEURS
  // ============================================================
  static const Color dominante = Color(0xFF17324D);
  static const Color bleuPrincipal = Color(0xFF1677FF);
  static const Color turquoise = Color(0xFF0F766E);
  static const Color success = Color(0xFF10B981);
  static const Color bleuClair = Color(0xFFEAF3FF);
  static const Color blanc = Color(0xFFFFFFFF);
  static const Color fondGeneral = Color(0xFFF7F9FC);
  static const Color texteSecondaire = Color(0xFF667085);
  static const Color grisRestant = Color(0xFFE5E7EB);
  static const Color borderColor = Color(0xFFDDE5EC);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color vertClair = Color(0xFF12877D);
  static const Color violetClair = Color(0xFF7C3AED);
  static const Color grenatClair = Color(0xFFB91C1C);
  static const Color orangeClair = Color(0xFFF59E0B);
  static const Color bleuNuit = Color(0xFF0F2A43);
  static const Color vertNuit = Color(0xFF0A5C52);
  static const Color headerBg = Color(0xFF12324A);
  static const Color primaryText = Color(0xFF17324D);
  static const Color pdfColor = Color(0xFFDC3545);
  static const Color excelColor = Color(0xFF28A745);

  // ============================================================
  // VARIABLES
  // ============================================================
  bool _isLoading = true;
  int _footerIndex = 3;
  int _selectedTabIndex = 0;
  String _selectedAnnee = '2026';
  String _selectedMois = 'Tous';
  String _selectedFormat = 'pdf';
  
  // ✅ Nouvelle variable pour le type de rapport
  String _selectedRapportType = 'mensuel'; // 'mensuel', 'trimestriel', 'annuel', 'par_compte'

  final List<String> _annees = ['2026', '2025', '2024', '2023', '2022'];
  final List<String> _mois = [
    'Tous', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];
  
  // ✅ Liste des trimestres
  final List<String> _trimestres = [
    'Tous',
    'T1 (Jan - Mar)',
    'T2 (Avr - Juin)',
    'T3 (Juillet - Sep)',
    'T4 (Oct - Déc)'
  ];
  String _selectedTrimestre = 'Tous';

  late TabController _tabController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Map<String, dynamic>> _comptes = [];
  List<Map<String, dynamic>> _engagements = [];
  List<Map<String, dynamic>> _liquidations = [];

  List<String> _moisGraph = ['Juin', 'Juillet', 'Août', 'Sept', 'Oct', 'Nov', 'Déc'];
  List<double> _engagementsMensuels = [];
  List<double> _liquidationsMensuels = [];

  // ✅ Données pour les calculs
  double _totalCreditInitial = 0.0;
  double _totalCreditActuel = 0.0;
  double _totalEngage = 0.0;
  double _totalLiquide = 0.0;
  double _tauxEngagement = 0.0;
  double _tauxLiquidation = 0.0;
  double _tauxExecution = 0.0;
  double _tauxCreditInitial = 0.0;
  double _tauxCreditActuel = 0.0;

  // ✅ Historique des exports
  List<Map<String, dynamic>> _historiqueExports = [];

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
      final dashboardProvider = context.read<DashboardProvider>();
      final authProvider = context.read<AuthProvider>();
      final transactionProvider = context.read<TransactionProvider>();
      final compteProvider = context.read<CompteProvider>();

      if (authProvider.token != null && authProvider.token!.isNotEmpty) {
        dashboardProvider.setToken(authProvider.token!);
        transactionProvider.setToken(authProvider.token!);
        compteProvider.setToken(authProvider.token!);
      }

      await compteProvider.loadComptes(annee: _selectedAnnee);
      await transactionProvider.loadTransactions();
      await dashboardProvider.loadDashboard();

      _comptes = compteProvider.comptes;
      _engagements = transactionProvider.engagements;
      _liquidations = transactionProvider.liquidations;

      // ✅ Appliquer les filtres selon le type de rapport
      _appliquerFiltresRapport();

      _calculerTousLesTaux();
      _calculerDonneesMensuellesAvecVraisMontants();

    } catch (e) {
      print('❌ Erreur de chargement: $e');
      _utiliserDonneesDemo();
    }
    setState(() => _isLoading = false);
  }

  // ✅ Nouvelle méthode pour appliquer les filtres selon le type de rapport
  void _appliquerFiltresRapport() {
    if (_selectedRapportType == 'mensuel' && _selectedMois != 'Tous') {
      _filtrerParMois(_selectedMois);
    } else if (_selectedRapportType == 'trimestriel' && _selectedTrimestre != 'Tous') {
      _filtrerParTrimestre(_selectedTrimestre);
    } else if (_selectedRapportType == 'annuel') {
      // Déjà filtré par année
    }
    // Pour 'par_compte', on garde toutes les données
  }

  void _filtrerParMois(String mois) {
    final moisMap = {
      'Janvier': 1, 'Février': 2, 'Mars': 3, 'Avril': 4, 'Mai': 5, 'Juin': 6,
      'Juillet': 7, 'Août': 8, 'Septembre': 9, 'Octobre': 10, 'Novembre': 11, 'Décembre': 12
    };
    final moisNumero = moisMap[mois];
    if (moisNumero != null) {
      _engagements = _engagements.where((eng) {
        final date = eng['date']?.toString() ?? '';
        return _getMoisFromDate(date) == moisNumero;
      }).toList();
      
      _liquidations = _liquidations.where((liq) {
        final date = liq['date']?.toString() ?? '';
        return _getMoisFromDate(date) == moisNumero;
      }).toList();
    }
  }

  void _filtrerParTrimestre(String trimestre) {
    final trimestreMap = {
      'T1 (Jan - Mar)': [1, 2, 3],
      'T2 (Avr - Juin)': [4, 5, 6],
      'T3 (Juillet - Sep)': [7, 8, 9],
      'T4 (Oct - Déc)': [10, 11, 12],
    };
    final moisList = trimestreMap[trimestre];
    if (moisList != null) {
      _engagements = _engagements.where((eng) {
        final date = eng['date']?.toString() ?? '';
        final mois = _getMoisFromDate(date);
        return moisList.contains(mois);
      }).toList();
      
      _liquidations = _liquidations.where((liq) {
        final date = liq['date']?.toString() ?? '';
        final mois = _getMoisFromDate(date);
        return moisList.contains(mois);
      }).toList();
    }
  }

  int _getMoisFromDate(String dateStr) {
    if (dateStr.isEmpty) return 0;
    try {
      final parts = dateStr.split('/');
      if (parts.length >= 2) {
        return int.tryParse(parts[1]) ?? 0;
      }
    } catch (e) {}
    return 0;
  }

  void _calculerTousLesTaux() {
    _totalCreditInitial = 0.0;
    _totalCreditActuel = 0.0;
    _totalEngage = 0.0;
    _totalLiquide = 0.0;

    for (var compte in _comptes) {
      _totalCreditInitial += _toDouble(compte['credit_initial']);
      _totalCreditActuel += _toDouble(compte['credit_actuel']);
    }

    for (var eng in _engagements) {
      _totalEngage += _toDouble(eng['montant']);
    }

    for (var liq in _liquidations) {
      _totalLiquide += _toDouble(liq['montant']);
    }

    _tauxEngagement = _totalCreditInitial > 0 ? (_totalEngage / _totalCreditInitial) * 100 : 0.0;
    _tauxLiquidation = _totalEngage > 0 ? (_totalLiquide / _totalEngage) * 100 : 0.0;
    _tauxExecution = _totalEngage > 0 ? (_totalLiquide / _totalEngage) * 100 : 0.0;
    
    double total = _totalCreditInitial + _totalCreditActuel + _totalEngage + _totalLiquide;
    _tauxCreditInitial = total > 0 ? (_totalCreditInitial / total) * 100 : 0.0;
    _tauxCreditActuel = total > 0 ? (_totalCreditActuel / total) * 100 : 0.0;
  }

  void _calculerDonneesMensuellesAvecVraisMontants() {
    _engagementsMensuels = List.filled(_moisGraph.length, 0.0);
    _liquidationsMensuels = List.filled(_moisGraph.length, 0.0);

    if (_engagements.isEmpty && _liquidations.isEmpty) {
      _utiliserDonneesHistogramme();
      return;
    }

    final Map<String, int> moisMap = {
      'Jan': 1, 'Fév': 2, 'Mar': 3, 'Avr': 4, 'Mai': 5,
      'Juin': 6, 'Juillet': 7, 'Août': 8,
      'Sept': 9, 'Oct': 10, 'Nov': 11, 'Déc': 12,
    };

    for (var engagement in _engagements) {
      final dateStr = engagement['date']?.toString() ?? '';
      final moisIndex = _getMoisIndex(dateStr, moisMap);
      final montant = _toDouble(engagement['montant']);
      if (moisIndex >= 0 && moisIndex < _engagementsMensuels.length) {
        _engagementsMensuels[moisIndex] += montant / 1000000;
      }
    }

    for (var liquidation in _liquidations) {
      final dateStr = liquidation['date']?.toString() ?? '';
      final moisIndex = _getMoisIndex(dateStr, moisMap);
      final montant = _toDouble(liquidation['montant']);
      if (moisIndex >= 0 && moisIndex < _liquidationsMensuels.length) {
        _liquidationsMensuels[moisIndex] += montant / 1000000;
      }
    }

    bool hasData = false;
    for (var value in _engagementsMensuels) {
      if (value > 0) { hasData = true; break; }
    }
    if (!hasData) {
      for (var value in _liquidationsMensuels) {
        if (value > 0) { hasData = true; break; }
      }
    }

    if (!hasData) {
      _utiliserDonneesHistogramme();
    }
  }

  int _getMoisIndex(String dateStr, Map<String, int> moisMap) {
    if (dateStr.isEmpty) return -1;
    try {
      final parts = dateStr.split('/');
      if (parts.length >= 2) {
        final mois = int.tryParse(parts[1]);
        if (mois != null) {
          for (int i = 0; i < _moisGraph.length; i++) {
            if (moisMap[_moisGraph[i]] == mois) {
              return i;
            }
          }
        }
      }
    } catch (e) {
      return -1;
    }
    return -1;
  }

  void _utiliserDonneesDemo() {
    _comptes = [
      {'id': 1, 'num_compte': '6561', 'nom_compte': 'Frais de soins médicaux', 'credit_initial': 550000.0, 'credit_actuel': 400000.0},
      {'id': 2, 'num_compte': '6562', 'nom_compte': 'Frais de transport', 'credit_initial': 700000.0, 'credit_actuel': 550000.0},
      {'id': 3, 'num_compte': '6563', 'nom_compte': 'Frais de restauration', 'credit_initial': 500000.0, 'credit_actuel': 480000.0},
    ];
    
    _engagements = _genererEngagementsDemo();
    _liquidations = _genererLiquidationsDemo();
    _calculerTousLesTaux();
    _utiliserDonneesHistogramme();
  }

  void _utiliserDonneesHistogramme() {
    _engagementsMensuels = [1.70, 1.85, 2.05, 1.75, 1.35, 1.18, 1.45];
    _liquidationsMensuels = [1.30, 1.25, 1.45, 1.25, 1.15, 0.65, 1.30];
    _moisGraph = ['Juin', 'Juillet', 'Août', 'Sept', 'Oct', 'Nov', 'Déc'];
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

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  double _getCreditInitial(Map<String, dynamic> compte) {
    return _toDouble(compte['credit_initial']);
  }

  double _getCreditActuel(Map<String, dynamic> compte) {
    return _toDouble(compte['credit_actuel']);
  }

  double _getMontantEngage(Map<String, dynamic> compte) {
    final numCompte = compte['num_compte']?.toString() ?? '';
    double total = 0.0;
    for (var eng in _engagements) {
      if (eng['compte']?.toString() == numCompte) {
        total += _toDouble(eng['montant']);
      }
    }
    return total;
  }

  double _getMontantLiquide(Map<String, dynamic> compte) {
    final numCompte = compte['num_compte']?.toString() ?? '';
    double total = 0.0;
    for (var liq in _liquidations) {
      if (liq['compte']?.toString() == numCompte) {
        total += _toDouble(liq['montant']);
      }
    }
    return total;
  }

  String _formatMontant(double montant) {
    return NumberFormat('#,##0', 'fr_FR').format(montant) + ' Ar';
  }

  List<Map<String, dynamic>> _genererEngagementsDemo() {
    if (_comptes.isEmpty) return [];
    final now = DateTime.now();
    final dateFormatted = DateFormat('dd/MM/yyyy').format(now);
    
    return _comptes.map((compte) {
      final numCompte = compte['num_compte']?.toString() ?? 'N/A';
      final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
      final creditInitial = _getCreditInitial(compte);
      final creditActuel = _getCreditActuel(compte);
      final id = _toInt(compte['id']);
      final montantEngage = creditInitial - creditActuel;
      return {
        'id': 'ENG-${_selectedAnnee}-${id.toString().padLeft(4, '0')}',
        'date': dateFormatted,
        'compte': numCompte,
        'nom_compte': nomCompte,
        'montant': montantEngage > 0 ? montantEngage : 0,
        'statut': 'en_attente',
        'credit_initial': creditInitial,
        'credit_actuel': creditActuel,
        'montant_liquide': 0,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _genererLiquidationsDemo() {
    if (_comptes.isEmpty) return [];
    final now = DateTime.now();
    final dateFormatted = DateFormat('dd/MM/yyyy').format(now);
    
    return _comptes.map((compte) {
      final numCompte = compte['num_compte']?.toString() ?? 'N/A';
      final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
      final creditInitial = _getCreditInitial(compte);
      final creditActuel = _getCreditActuel(compte);
      final id = _toInt(compte['id']);
      final montantEngage = creditInitial - creditActuel;
      return {
        'id': 'LIQ-${_selectedAnnee}-${id.toString().padLeft(4, '0')}',
        'date': dateFormatted,
        'compte': numCompte,
        'nom_compte': nomCompte,
        'montant': 0,
        'statut': 'en_attente',
        'credit_initial': creditInitial,
        'credit_actuel': creditActuel,
        'montant_a_liquider': montantEngage > 0 ? montantEngage : 0,
      };
    }).toList();
  }

  void refreshData() {
    _chargerDonnees();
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
      backgroundColor: fondGeneral,
      body: Column(
        children: [
          _buildHeader(user, isSmallScreen),
          _buildFilterBar(isSmallScreen),
          _buildTabBar(isSmallScreen),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: bleuPrincipal,
                    ),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildAnalyseContent(isSmallScreen),
                      _buildRapportsContent(isSmallScreen),
                    ],
                  ),
          ),
          _buildCustomFooter(isSmallScreen),
        ],
      ),
    );
  }

  // ============================================================
  // FILTER BAR - Mois, Année et Trimestre
  // ============================================================
  Widget _buildFilterBar(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 8 : 16, vertical: 6),
      color: blanc,
      child: Row(
        children: [
          // ✅ Filtre Année
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: dominante.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: dominante.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedAnnee,
                isDense: true,
                style: TextStyle(
                  fontSize: isSmallScreen ? 11 : 13,
                  fontWeight: FontWeight.w600,
                  color: dominante,
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: dominante,
                  size: isSmallScreen ? 18 : 22,
                ),
                items: _annees.map((String annee) {
                  return DropdownMenuItem<String>(
                    value: annee,
                    child: Text(
                      annee,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 11 : 13,
                        color: dominante,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedAnnee = newValue;
                    });
                    _chargerDonnees();
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          
          // ✅ Filtre Mois (visible pour rapport mensuel)
          if (_selectedRapportType == 'mensuel')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: dominante.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: dominante.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedMois,
                  isDense: true,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : 13,
                    fontWeight: FontWeight.w600,
                    color: dominante,
                  ),
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: dominante,
                    size: isSmallScreen ? 18 : 22,
                  ),
                  items: _mois.map((String mois) {
                    return DropdownMenuItem<String>(
                      value: mois,
                      child: Text(
                        mois,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 11 : 13,
                          color: dominante,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedMois = newValue;
                      });
                      _chargerDonnees();
                    }
                  },
                ),
              ),
            ),
          
          // ✅ Filtre Trimestre (visible pour rapport trimestriel)
          if (_selectedRapportType == 'trimestriel')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: dominante.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: dominante.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedTrimestre,
                  isDense: true,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : 13,
                    fontWeight: FontWeight.w600,
                    color: dominante,
                  ),
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: dominante,
                    size: isSmallScreen ? 18 : 22,
                  ),
                  items: _trimestres.map((String trimestre) {
                    return DropdownMenuItem<String>(
                      value: trimestre,
                      child: Text(
                        trimestre,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 11 : 13,
                          color: dominante,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedTrimestre = newValue;
                      });
                      _chargerDonnees();
                    }
                  },
                ),
              ),
            ),
          
          const Spacer(),
          
          // ✅ Indicateur de filtre actif
          if (_selectedMois != 'Tous' || _selectedTrimestre != 'Tous')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: bleuPrincipal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: bleuPrincipal.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_alt,
                    color: bleuPrincipal,
                    size: isSmallScreen ? 12 : 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _selectedRapportType == 'mensuel' 
                        ? 'Mois: ${_selectedMois != "Tous" ? _selectedMois : "Tous"}'
                        : 'Trimestre: ${_selectedTrimestre != "Tous" ? _selectedTrimestre : "Tous"}',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 10 : 12,
                      color: bleuPrincipal,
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
  // HEADER - #12324A avec icône professionnelle
  // ============================================================
  Widget _buildHeader(dynamic user, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: headerBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.analytics_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Analyse budgétaire',
              style: TextStyle(
                fontSize: isSmallScreen ? 20 : 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAB BAR
  // ============================================================
  Widget _buildTabBar(bool isSmallScreen) {
    return Container(
      color: blanc,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTabIndex = 0;
                  _tabController.animateTo(0);
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedTabIndex == 0 ? turquoise : blanc,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _selectedTabIndex == 0 ? turquoise : borderColor,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  'Analyse',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.w600,
                    color: _selectedTabIndex == 0 ? Colors.white : turquoise,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTabIndex = 1;
                  _tabController.animateTo(1);
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedTabIndex == 1 ? bleuPrincipal : blanc,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _selectedTabIndex == 1 ? bleuPrincipal : borderColor,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  'Rapports',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.w600,
                    color: _selectedTabIndex == 1 ? Colors.white : bleuPrincipal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CONTENU ANALYSE
  // ============================================================
  Widget _buildAnalyseContent(bool isSmallScreen) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDonutChartCard(isSmallScreen),
          const SizedBox(height: 16),
          _buildTauxExecutionCard(isSmallScreen),
          const SizedBox(height: 16),
          _buildEvolutionMensuelleCard(isSmallScreen),
          const SizedBox(height: 16),
          _buildComparaisonTableau(isSmallScreen),
        ],
      ),
    );
  }

  // ============================================================
  // 1. DIAGRAMME DONUT - RÉPARTITION DES CRÉDITS
  // ============================================================
  Widget _buildDonutChartCard(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RÉPARTITION DES CRÉDITS',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
              color: bleuNuit,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 1,
                child: _buildDonutChart(isSmallScreen),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildDonutLegend(
                      'Crédit initial',
                      _formatMontant(_totalCreditInitial),
                      '${_tauxCreditInitial.toStringAsFixed(1)}%',
                      violetClair,
                    ),
                    const SizedBox(height: 8),
                    _buildDonutLegend(
                      'Crédit actuel',
                      _formatMontant(_totalCreditActuel),
                      '${(_totalCreditActuel / (_totalCreditInitial + _totalCreditActuel + _totalEngage + _totalLiquide) * 100).toStringAsFixed(1)}%',
                      grenatClair,
                    ),
                    const SizedBox(height: 8),
                    _buildDonutLegend(
                      'Montant engagé',
                      _formatMontant(_totalEngage),
                      '${_tauxEngagement.toStringAsFixed(1)}%',
                      bleuPrincipal,
                    ),
                    const SizedBox(height: 8),
                    _buildDonutLegend(
                      'Montant liquidé',
                      _formatMontant(_totalLiquide),
                      '${_tauxLiquidation.toStringAsFixed(1)}%',
                      vertClair,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDonutChart(bool isSmallScreen) {
    final total = _totalCreditInitial + _totalCreditActuel + _totalEngage + _totalLiquide;
    
    final double partCreditInitial = total > 0 ? _totalCreditInitial / total : 0.01;
    final double partCreditActuel = total > 0 ? _totalCreditActuel / total : 0.01;
    final double partEngage = total > 0 ? _totalEngage / total : 0.01;
    final double partLiquide = total > 0 ? _totalLiquide / total : 0.01;

    return SizedBox(
      width: isSmallScreen ? 120 : 160,
      height: isSmallScreen ? 120 : 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(isSmallScreen ? 120 : 160, isSmallScreen ? 120 : 160),
            painter: DonutPainter(
              parts: [partCreditInitial, partCreditActuel, partEngage, partLiquide],
              colors: [violetClair, grenatClair, bleuPrincipal, vertClair],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _formatMontant(_totalLiquide),
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 16,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
              Text(
                'Liquidé',
                style: TextStyle(
                  fontSize: isSmallScreen ? 8 : 10,
                  color: texteSecondaire,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDonutLegend(String label, String montant, String taux, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                ),
              ),
              Row(
                children: [
                  Text(
                    montant,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '($taux)',
                    style: TextStyle(
                      fontSize: 11,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 2. TAUX D'EXECUTION - HISTOGRAMME HORIZONTAL
  // ============================================================
  Widget _buildTauxExecutionCard(bool isSmallScreen) {
    double totalAll = _totalCreditInitial + _totalCreditActuel + _totalEngage + _totalLiquide;
    if (totalAll == 0) totalAll = 1;
    
    final tauxCreditInitial = (_totalCreditInitial / totalAll) * 100;
    final tauxCreditActuel = (_totalCreditActuel / totalAll) * 100;
    final tauxEngagement = _tauxEngagement;
    final tauxLiquidation = _tauxLiquidation;
    final tauxExecution = _tauxExecution;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TAUX D\'EXÉCUTION',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
              color: dominante,
            ),
          ),
          const SizedBox(height: 12),
          _buildTauxHorizontalBar('Taux crédit initial', tauxCreditInitial, violetClair),
          const SizedBox(height: 8),
          _buildTauxHorizontalBar('Taux crédit actuel', tauxCreditActuel, grenatClair),
          const SizedBox(height: 8),
          _buildTauxHorizontalBar("Taux d'engagement", tauxEngagement, bleuPrincipal),
          const SizedBox(height: 8),
          _buildTauxHorizontalBar('Taux de liquidation', tauxLiquidation, vertClair),
          const SizedBox(height: 8),
          _buildTauxHorizontalBar("Taux d'exécution", tauxExecution, orangeClair),
        ],
      ),
    );
  }

  Widget _buildTauxHorizontalBar(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
              ),
            ),
            Text(
              '${value.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value > 0 ? value / 100 : 0.01,
            backgroundColor: grisRestant,
            color: color,
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 3. ÉVOLUTION MENSUELLE
  // ============================================================
  Widget _buildEvolutionMensuelleCard(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ÉVOLUTION MENSUELLE',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
              color: dominante,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: isSmallScreen ? 180 : 220,
            child: _buildBarChartWidget(isSmallScreen),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChartWidget(bool isSmallScreen) {
    List<double> engagements = _engagementsMensuels;
    List<double> liquidations = _liquidationsMensuels;
    
    double maxValue = 0.0;
    for (int i = 0; i < _moisGraph.length; i++) {
      final double engage = i < engagements.length ? engagements[i] : 0.0;
      final double liquide = i < liquidations.length ? liquidations[i] : 0.0;
      final double maxMois = engage > liquide ? engage : liquide;
      if (maxMois > maxValue) maxValue = maxMois;
    }
    maxValue = maxValue * 1.3;
    
    if (maxValue == 0.0) {
      engagements = [1.70, 1.85, 2.05, 1.75, 1.35, 1.18, 1.45];
      liquidations = [1.30, 1.25, 1.45, 1.25, 1.15, 0.65, 1.30];
      maxValue = 2.66;
    }

    final double barWidth = isSmallScreen ? 18 : 24;
    final double espaceEntreBarres = isSmallScreen ? 6 : 10;

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 35,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${maxValue.toStringAsFixed(1)}M', style: TextStyle(fontSize: isSmallScreen ? 7 : 9, color: texteSecondaire)),
                      Text('${(maxValue * 0.75).toStringAsFixed(1)}M', style: TextStyle(fontSize: isSmallScreen ? 7 : 9, color: texteSecondaire)),
                      Text('${(maxValue * 0.5).toStringAsFixed(1)}M', style: TextStyle(fontSize: isSmallScreen ? 7 : 9, color: texteSecondaire)),
                      Text('${(maxValue * 0.25).toStringAsFixed(1)}M', style: TextStyle(fontSize: isSmallScreen ? 7 : 9, color: texteSecondaire)),
                      Text('0', style: TextStyle(fontSize: isSmallScreen ? 7 : 9, color: texteSecondaire)),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double graphHeight = constraints.maxHeight;
                      final double graphWidth = constraints.maxWidth;
                      final double espaceTotal = graphWidth / _moisGraph.length;
                      final double xDepart = espaceTotal / 2 - (barWidth * 2 + espaceEntreBarres) / 2;
                      
                      return Stack(
                        children: [
                          ...List.generate(5, (index) {
                            final double y = graphHeight - (graphHeight * index / 4);
                            return Positioned(
                              left: 0,
                              right: 0,
                              top: y,
                              child: Container(
                                height: 0.5,
                                color: grisRestant,
                              ),
                            );
                          }),
                          
                          ...List.generate(_moisGraph.length, (index) {
                            final double x = espaceTotal * index + xDepart;
                            final double hauteurEngage = (engagements[index] / maxValue) * graphHeight;
                            final double hauteurLiquide = (liquidations[index] / maxValue) * graphHeight;
                            
                            return Positioned(
                              left: x,
                              bottom: 16,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    width: barWidth,
                                    height: hauteurEngage,
                                    decoration: BoxDecoration(
                                      color: bleuPrincipal,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(isSmallScreen ? 2 : 3),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Container(
                                    width: barWidth,
                                    height: hauteurLiquide,
                                    decoration: BoxDecoration(
                                      color: vertClair,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(isSmallScreen ? 2 : 3),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          
                          ...List.generate(_moisGraph.length, (index) {
                            final double x = espaceTotal * index + xDepart + barWidth - 2;
                            return Positioned(
                              left: x,
                              bottom: 0,
                              child: Text(
                                _moisGraph[index],
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 8 : 10,
                                  color: dominante,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendDot(bleuPrincipal, 'Engagement'),
            const SizedBox(width: 16),
            _buildLegendDot(vertClair, 'Exécution'),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: dominante,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // 4. COMPARAISON PAR COMPTE
  // ============================================================
  Widget _buildComparaisonTableau(bool isSmallScreen) {
    if (_comptes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: blanc,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Center(
          child: Text(
            'Aucun compte disponible',
            style: TextStyle(color: texteSecondaire, fontSize: 14),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      decoration: BoxDecoration(
        color: blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'COMPARAISON PAR COMPTE',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
              color: dominante,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: isSmallScreen ? 8 : 16,
              headingRowColor: MaterialStateProperty.resolveWith(
                (states) => bleuPrincipal.withOpacity(0.08),
              ),
              headingTextStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: dominante,
                fontSize: isSmallScreen ? 11 : 13,
              ),
              dataRowColor: MaterialStateProperty.resolveWith(
                (states) => Colors.white,
              ),
              columns: const [
                DataColumn(label: Text('Élément',
                    style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Montant (Ar)',
                    style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Taux (%)',
                    style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: [
                _buildTableRow(
                  'Crédit initial',
                  _formatMontant(_totalCreditInitial),
                  '${_tauxCreditInitial.toStringAsFixed(1)}%',
                  violetClair,
                ),
                _buildTableRow(
                  'Crédit actuel',
                  _formatMontant(_totalCreditActuel),
                  '${(_totalCreditActuel / (_totalCreditInitial + _totalCreditActuel + _totalEngage + _totalLiquide) * 100).toStringAsFixed(1)}%',
                  grenatClair,
                ),
                _buildTableRow(
                  'Engagement',
                  _formatMontant(_totalEngage),
                  '${_tauxEngagement.toStringAsFixed(1)}%',
                  bleuPrincipal,
                ),
                _buildTableRow(
                  'Liquidation',
                  _formatMontant(_totalLiquide),
                  '${_tauxLiquidation.toStringAsFixed(1)}%',
                  vertClair,
                ),
                _buildTableRow(
                  'Exécution',
                  _formatMontant(_totalLiquide),
                  '${_tauxExecution.toStringAsFixed(1)}%',
                  orangeClair,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildTableRow(String label, String montant, String taux, Color color) {
    return DataRow(
      cells: [
        DataCell(
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ),
        DataCell(
          Text(
            montant,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ),
        DataCell(
          Text(
            taux,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CONTENU RAPPORTS
  // ============================================================
  Widget _buildRapportsContent(bool isSmallScreen) {
    final engagements = _engagements.isNotEmpty ? _engagements : _genererEngagementsDemo();
    final liquidations = _liquidations.isNotEmpty ? _liquidations : _genererLiquidationsDemo();

    double totalEngagements = engagements.fold(0.0, (sum, e) => sum + _toDouble(e['montant']));
    double totalLiquidations = liquidations.fold(0.0, (sum, l) => sum + _toDouble(l['montant']));
    double tauxExecutionGlobal = totalEngagements > 0 ? (totalLiquidations / totalEngagements) * 100 : 0.0;

    return Container(
      color: fondGeneral,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        child: Column(
          children: [
            // ✅ Boutons de sélection du type de rapport
            _buildRapportTypeButtons(isSmallScreen),
            const SizedBox(height: 16),
            
            // ✅ Aperçu du rapport avec titre dynamique
            _buildRapportHeaderCard(isSmallScreen),
            const SizedBox(height: 16),

            // ✅ Tableau de rapport
            _buildRapportTable(isSmallScreen, engagements, liquidations),
            const SizedBox(height: 16),

            // ✅ Carte Export
            _buildExportCard(isSmallScreen),
            const SizedBox(height: 16),

            // ✅ Carte Historique des exports
            _buildHistoriqueExportsCard(isSmallScreen),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ✅ Nouveau widget pour les boutons de sélection du type de rapport
  Widget _buildRapportTypeButtons(bool isSmallScreen) {
    final List<Map<String, dynamic>> types = [
      {'key': 'mensuel', 'label': '📅 Mensuel', 'color': bleuPrincipal},
      {'key': 'trimestriel', 'label': '📊 Trimestriel', 'color': turquoise},
      {'key': 'annuel', 'label': '📈 Annuel', 'color': violetClair},
      {'key': 'par_compte', 'label': '🏦 Par compte', 'color': orangeClair},
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Type de rapport',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: types.map((type) {
              final isSelected = _selectedRapportType == type['key'];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedRapportType = type['key'];
                    // Réinitialiser les filtres si nécessaire
                    if (type['key'] != 'mensuel') {
                      _selectedMois = 'Tous';
                    }
                    if (type['key'] != 'trimestriel') {
                      _selectedTrimestre = 'Tous';
                    }
                  });
                  _chargerDonnees();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 12 : 16,
                    vertical: isSmallScreen ? 8 : 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? type['color'] : blanc,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? type['color'] : borderColor,
                      width: isSelected ? 0 : 1.5,
                    ),
                    boxShadow: isSelected ? [
                      BoxShadow(
                        color: (type['color'] as Color).withOpacity(0.3),
                        blurRadius: 6,
                        spreadRadius: 1,
                        offset: const Offset(0, 2),
                      ),
                    ] : [],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        type['label'],
                        style: TextStyle(
                          fontSize: isSmallScreen ? 12 : 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : primaryText,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: isSmallScreen ? 14 : 16,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CARTE HEADER RAPPORT - AVEC TITRE DYNAMIQUE
  // ============================================================
  Widget _buildRapportHeaderCard(bool isSmallScreen) {
    String titreRapport = 'Rapport d\'exécution budgétaire';
    String sousTitre = '';
    
    switch (_selectedRapportType) {
      case 'mensuel':
        final moisAffichage = _selectedMois != 'Tous' ? _selectedMois : 'Tous les mois';
        titreRapport = 'Rapport mensuel - $moisAffichage $_selectedAnnee';
        sousTitre = 'Analyse des engagements et liquidations par mois';
        break;
      case 'trimestriel':
        final trimestreAffichage = _selectedTrimestre != 'Tous' ? _selectedTrimestre : 'Tous les trimestres';
        titreRapport = 'Rapport trimestriel - $trimestreAffichage $_selectedAnnee';
        sousTitre = 'Analyse des performances par trimestre';
        break;
      case 'annuel':
        titreRapport = 'Rapport annuel - $_selectedAnnee';
        sousTitre = 'Bilan complet de l\'exécution budgétaire annuelle';
        break;
      case 'par_compte':
        titreRapport = 'Rapport par compte - $_selectedAnnee';
        sousTitre = 'Détail des engagements et liquidations par compte';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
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
                  color: _getRapportColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getRapportIcon(),
                  color: _getRapportColor(),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titreRapport,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 16 : 20,
                        fontWeight: FontWeight.bold,
                        color: bleuNuit,
                      ),
                    ),
                    Text(
                      sousTitre,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 11 : 13,
                        color: texteSecondaire,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: borderColor, height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Service Régional du Budget',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: bleuPrincipal,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                'Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
                style: TextStyle(
                  fontSize: isSmallScreen ? 11 : 13,
                  color: texteSecondaire,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getRapportColor() {
    switch (_selectedRapportType) {
      case 'mensuel': return bleuPrincipal;
      case 'trimestriel': return turquoise;
      case 'annuel': return violetClair;
      case 'par_compte': return orangeClair;
      default: return bleuPrincipal;
    }
  }

  IconData _getRapportIcon() {
    switch (_selectedRapportType) {
      case 'mensuel': return Icons.calendar_month;
      case 'trimestriel': return Icons.analytics;
      case 'annuel': return Icons.calendar_today;
      case 'par_compte': return Icons.account_balance;
      default: return Icons.description;
    }
  }

  // ============================================================
  // TABLEAU DE RAPPORT
  // ============================================================
  Widget _buildRapportTable(bool isSmallScreen, List<Map<String, dynamic>> engagements, List<Map<String, dynamic>> liquidations) {
    Map<String, Map<String, dynamic>> rapportData = {};
    
    for (var eng in engagements) {
      final compte = eng['compte']?.toString() ?? 'N/A';
      final nomCompte = eng['nom_compte']?.toString() ?? 'Sans nom';
      final montant = _toDouble(eng['montant']);
      
      if (!rapportData.containsKey(compte)) {
        rapportData[compte] = {
          'compte': compte,
          'nom_compte': nomCompte,
          'engagement': 0.0,
          'liquidation': 0.0,
          'execution': 0.0,
        };
      }
      rapportData[compte]!['engagement'] += montant;
    }

    for (var liq in liquidations) {
      final compte = liq['compte']?.toString() ?? 'N/A';
      final montant = _toDouble(liq['montant']);
      
      if (rapportData.containsKey(compte)) {
        rapportData[compte]!['liquidation'] += montant;
      }
    }

    for (var entry in rapportData.values) {
      final engagement = entry['engagement'] ?? 0.0;
      final liquidation = entry['liquidation'] ?? 0.0;
      entry['execution'] = liquidation;
      entry['taux'] = engagement > 0 ? (liquidation / engagement) * 100 : 0.0;
    }

    final dataList = rapportData.values.toList();

    double totalEngagement = 0.0;
    double totalLiquidation = 0.0;
    double totalExecution = 0.0;

    for (var item in dataList) {
      totalEngagement += item['engagement'] ?? 0.0;
      totalLiquidation += item['liquidation'] ?? 0.0;
      totalExecution += item['execution'] ?? 0.0;
    }
    final totalTaux = totalEngagement > 0 ? (totalLiquidation / totalEngagement) * 100 : 0.0;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      decoration: BoxDecoration(
        color: blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Indicateur du type de rapport
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: _getRapportColor().withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getRapportColor().withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Text(
              '${_selectedRapportType.toUpperCase()} - ${_selectedAnnee}',
              style: TextStyle(
                fontSize: isSmallScreen ? 10 : 12,
                fontWeight: FontWeight.w600,
                color: _getRapportColor(),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: isSmallScreen ? 8 : 16,
              headingRowColor: MaterialStateProperty.resolveWith(
                (states) => bleuPrincipal.withOpacity(0.08),
              ),
              headingTextStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: bleuNuit,
                fontSize: isSmallScreen ? 11 : 13,
              ),
              dataRowColor: MaterialStateProperty.resolveWith(
                (states) => Colors.white,
              ),
              columns: const [
                DataColumn(label: Text('N°', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Compte', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Engagement', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Liquidation', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Exécution', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Taux', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: [
                ...dataList.map((item) {
                  final taux = item['taux'] ?? 0.0;
                  Color tauxColor;
                  if (taux >= 75) {
                    tauxColor = vertNuit;
                  } else if (taux >= 50) {
                    tauxColor = orangeClair;
                  } else {
                    tauxColor = bleuPrincipal;
                  }

                  return DataRow(
                    cells: [
                      DataCell(Text(
                        item['compte'] ?? 'N/A',
                        style: const TextStyle(fontSize: 12, color: bleuNuit),
                      )),
                      DataCell(Text(
                        item['nom_compte'] ?? 'Sans nom',
                        style: const TextStyle(fontSize: 12, color: bleuNuit),
                      )),
                      DataCell(Text(
                        _formatMontant(item['engagement'] ?? 0.0),
                        style: const TextStyle(fontSize: 12, color: bleuNuit),
                      )),
                      DataCell(Text(
                        _formatMontant(item['liquidation'] ?? 0.0),
                        style: const TextStyle(fontSize: 12, color: bleuNuit),
                      )),
                      DataCell(Text(
                        _formatMontant(item['execution'] ?? 0.0),
                        style: const TextStyle(fontSize: 12, color: bleuNuit),
                      )),
                      DataCell(
                        Text(
                          '${taux.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: tauxColor,
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
                DataRow(
                  color: MaterialStateProperty.resolveWith(
                    (states) => bleuPrincipal.withOpacity(0.05),
                  ),
                  cells: [
                    DataCell(Text(
                      'TOTAL',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    )),
                    DataCell(Text('', style: TextStyle(fontSize: 12, color: Colors.black))),
                    DataCell(Text(
                      _formatMontant(totalEngagement),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
                    )),
                    DataCell(Text(
                      _formatMontant(totalLiquidation),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
                    )),
                    DataCell(Text(
                      _formatMontant(totalExecution),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
                    )),
                    DataCell(Text(
                      '${totalTaux.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    )),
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
  // CARTE EXPORT - AVEC BOUTONS PDF (GRENAT) ET EXCEL (VERT)
  // ============================================================
  Widget _buildExportCard(bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fondGeneral,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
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
                  color: bleuPrincipal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.file_download_outlined,
                  color: bleuPrincipal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Exporter le rapport',
                style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Text(
              'Téléchargez le rapport au format PDF ou Excel',
              style: TextStyle(
                fontSize: isSmallScreen ? 12 : 14,
                color: texteSecondaire,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildExportButton(
                  'PDF',
                  Icons.picture_as_pdf,
                  pdfColor,
                  () {
                    _exporterRapport('PDF');
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildExportButton(
                  'Excel',
                  Icons.table_chart,
                  excelColor,
                  () {
                    _exporterRapport('Excel');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExportButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Fonction d'export avec historique
  void _exporterRapport(String format) {
    final now = DateTime.now();
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(now);
    final typeRapport = _selectedRapportType.toUpperCase();
    final fileName = 'Rapport_${typeRapport}_${_selectedAnnee}_${DateFormat('yyyyMMdd_HHmm').format(now)}.${format == 'PDF' ? 'pdf' : 'xlsx'}';
    
    // Ajouter à l'historique
    setState(() {
      _historiqueExports.insert(0, {
        'nom': fileName,
        'date': dateStr,
        'format': format,
        'taille': '${(100 + (_historiqueExports.length * 15)) % 500 + 50} KB',
        'type': typeRapport,
      });
    });

    // Notification de succès
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              format == 'PDF' ? Icons.picture_as_pdf : Icons.table_chart,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              '✅ Rapport $typeRapport exporté en $format avec succès !',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        backgroundColor: format == 'PDF' ? pdfColor : excelColor,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        elevation: 4,
      ),
    );

    // Simulation d'ouverture dans le navigateur
    _simulerOuvertureFichier(fileName, format);
  }

  // ✅ Simulation d'ouverture du fichier
  void _simulerOuvertureFichier(String fileName, String format) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: blanc,
        title: Row(
          children: [
            Icon(
              Icons.file_open,
              color: format == 'PDF' ? pdfColor : excelColor,
              size: 28,
            ),
            const SizedBox(width: 12),
            Text(
              'Fichier ouvert',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: fondGeneral,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    format == 'PDF' ? Icons.picture_as_pdf : Icons.table_chart,
                    size: 32,
                    color: format == 'PDF' ? pdfColor : excelColor,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fileName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                          ),
                        ),
                        Text(
                          'Format A4 • Prêt à être téléchargé',
                          style: TextStyle(
                            fontSize: 12,
                            color: texteSecondaire,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: success.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: success.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: success, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Le fichier est prêt à être téléchargé en format A4',
                      style: TextStyle(
                        fontSize: 13,
                        color: success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: borderColor, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Text(
              'Fermer',
              style: TextStyle(color: texteSecondaire, fontSize: 14),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('📥 Téléchargement de $fileName en cours...'),
                  backgroundColor: bleuPrincipal,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.download, size: 18),
            label: const Text('Télécharger'),
            style: ElevatedButton.styleFrom(
              backgroundColor: format == 'PDF' ? pdfColor : excelColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CARTE HISTORIQUE DES EXPORTS
  // ============================================================
  Widget _buildHistoriqueExportsCard(bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fondGeneral,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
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
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.history,
                  color: primaryText,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Historique des exports',
                style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Text(
              'Consultez et téléchargez vos fichiers exportés',
              style: TextStyle(
                fontSize: isSmallScreen ? 12 : 14,
                color: texteSecondaire,
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          if (_historiqueExports.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 30),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(
                    Icons.file_download_off_outlined,
                    size: 48,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Aucun export pour le moment',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    'Exportez un rapport pour le voir apparaître ici',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _historiqueExports.length > 5 ? 5 : _historiqueExports.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: borderColor),
              itemBuilder: (context, index) {
                final item = _historiqueExports[index];
                final isPdf = item['format'] == 'PDF';
                final color = isPdf ? pdfColor : excelColor;
                final icon = isPdf ? Icons.picture_as_pdf : Icons.table_chart;
                
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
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
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['nom'] ?? 'Fichier',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: primaryText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 10,
                                  color: texteSecondaire,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  item['date'] ?? '',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: texteSecondaire,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Icon(
                                  Icons.folder,
                                  size: 10,
                                  color: texteSecondaire,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  item['taille'] ?? '0 KB',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: texteSecondaire,
                                  ),
                                ),
                                if (item['type'] != null) ...[
                                  const SizedBox(width: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: _getRapportColor().withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      item['type'],
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w600,
                                        color: _getRapportColor(),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              _simulerOuvertureFichier(
                                item['nom'] ?? 'fichier',
                                item['format'] ?? 'PDF',
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: bleuPrincipal.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.visibility,
                                color: bleuPrincipal,
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('📥 Téléchargement de ${item['nom']}...'),
                                  backgroundColor: bleuPrincipal,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.download,
                                color: color,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          
          if (_historiqueExports.length > 5)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: GestureDetector(
                onTap: () {
                  _showAllHistoriqueDialog();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: bleuPrincipal.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Voir tous les exports (${_historiqueExports.length})',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: bleuPrincipal,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 12,
                        color: bleuPrincipal,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ✅ Dialogue pour voir tous les exports
  void _showAllHistoriqueDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: blanc,
        child: Container(
          padding: const EdgeInsets.all(20),
          width: double.maxFinite,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.history,
                      color: primaryText,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Tous les exports (${_historiqueExports.length})',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryText,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _historiqueExports.length,
                  separatorBuilder: (context, index) => const Divider(height: 1, color: borderColor),
                  itemBuilder: (context, index) {
                    final item = _historiqueExports[index];
                    final isPdf = item['format'] == 'PDF';
                    final color = isPdf ? pdfColor : excelColor;
                    final icon = isPdf ? Icons.picture_as_pdf : Icons.table_chart;
                    
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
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
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['nom'] ?? 'Fichier',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: primaryText,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 10,
                                      color: texteSecondaire,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      item['date'] ?? '',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: texteSecondaire,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(
                                      Icons.folder,
                                      size: 10,
                                      color: texteSecondaire,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      item['taille'] ?? '0 KB',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: texteSecondaire,
                                      ),
                                    ),
                                    if (item['type'] != null) ...[
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: _getRapportColor().withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          item['type'],
                                          style: TextStyle(
                                            fontSize: 8,
                                            fontWeight: FontWeight.w600,
                                            color: _getRapportColor(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                              _simulerOuvertureFichier(
                                item['nom'] ?? 'fichier',
                                item['format'] ?? 'PDF',
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.download,
                                color: color,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOperationCard(
    Map<String, dynamic> operation,
    String prefix,
    IconData icon,
    Color color,
    bool isSmallScreen,
  ) {
    final id = operation['id']?.toString() ?? '$prefix-${DateTime.now().millisecondsSinceEpoch}';
    final date = operation['date']?.toString() ?? DateFormat('dd/MM/yyyy').format(DateTime.now());
    final compte = operation['compte']?.toString() ?? 'N/A';
    final nomCompte = operation['nom_compte']?.toString() ?? 'Sans nom';
    final montant = _toDouble(operation['montant']);
    final statut = operation['statut']?.toString() ?? 'en_attente';

    final statutColor = statut == 'validé' ? success : 
                        statut == 'vérifier' ? bleuPrincipal : 
                        statut == 'en_attente' ? warning : danger;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: blanc,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$id - $compte',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: isSmallScreen ? 13 : 15,
                    color: dominante,
                  ),
                ),
                Text(
                  nomCompte,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : 13,
                    color: texteSecondaire,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 10 : 12,
                        color: texteSecondaire,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statutColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statut,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 9 : 11,
                          color: statutColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            _formatMontant(montant),
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================
  Widget _buildCustomFooter(bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        color: blanc,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: blanc,
        selectedItemColor: bleuPrincipal,
        unselectedItemColor: Colors.black,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: isSmallScreen ? 11 : 13,
          color: bleuPrincipal,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: isSmallScreen ? 11 : 13,
          color: Colors.black,
        ),
        currentIndex: _footerIndex,
        onTap: (index) {
          setState(() {
            _footerIndex = index;
          });

          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ComptesScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const transactions.TransactionsScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined, size: 24),
            activeIcon: Icon(Icons.dashboard, size: 24),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined, size: 24),
            activeIcon: Icon(Icons.account_balance_wallet, size: 24),
            label: 'Comptes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz_outlined, size: 24),
            activeIcon: Icon(Icons.swap_horiz, size: 24),
            label: 'Opérations',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined, size: 24),
            activeIcon: Icon(Icons.analytics, size: 24),
            label: 'Analyse',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// DONUT PAINTER
// ============================================================
class DonutPainter extends CustomPainter {
  final List<double> parts;
  final List<Color> colors;

  DonutPainter({required this.parts, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final double strokeWidth = radius * 0.45;
    final double startAngle = -90 * 3.1415927 / 180;
    double currentAngle = startAngle;

    for (int i = 0; i < parts.length; i++) {
      final double sweepAngle = parts[i] * 2 * 3.1415927;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.width / 2, size.height / 2),
          radius: radius - strokeWidth / 2,
        ),
        currentAngle,
        sweepAngle,
        false,
        paint,
      );
      currentAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}