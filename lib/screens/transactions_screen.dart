// lib/screens/transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/compte_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/dashboard_provider.dart';
import '../screens/home_screen.dart';
import 'comptes_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  // ✅ COULEURS
  static const Color principal = Color(0xFF1677FF);
  static const Color dominante = Color(0xFF17324D);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color success = Color(0xFF0F766E);
  static const Color vertClair = Color(0xFF12877D);
  static const Color blanc = Color(0xFFFFFFFF);
  static const Color fondGeneral = Color(0xFFF7F9FC);
  static const Color texteSecondaire = Color(0xFF667085);
  static const Color borderColor = Color(0xFFDDE5EC);
  static const Color background = Color(0xFFF7F9FC);
  static const Color vertValide = Color(0xFFDFF7EF);
  static const Color orangeAttente = Color(0xFFFEF3C7);
  static const Color rougeRejete = Color(0xFFFEE2E2);
  static const Color bleuEnCours = Color(0xFFEAF3FF);
  static const Color headerBg = Color(0xFF12324A);
  static const Color blueColor = Color(0xFF1976D2);
  static const Color greenColor = Color(0xFF12877D);

  // ✅ Filtres
  String _selectedStatut = 'Tous';
  final List<String> _statuts = ['Tous', 'Validé', 'En attente', 'En cours', 'Rejeté'];

  int _selectedTabIndex = 0;
  String _selectedCompte = '';
  final TextEditingController _montantController = TextEditingController();
  final TextEditingController _rechercheController = TextEditingController();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _footerIndex = 2;

  Map<String, Map<String, dynamic>> _comptesData = {};
  List<String> _compteList = [];
  List<Map<String, dynamic>> _engagements = [];
  List<Map<String, dynamic>> _liquidations = [];

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  double _tauxEngagementGlobal = 0.0;
  double _tauxLiquidationGlobal = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadComptes();
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _montantController.dispose();
    _rechercheController.dispose();
    super.dispose();
  }

  Future<void> _loadComptes() async {
    final provider = context.read<CompteProvider>();
    final authProvider = context.read<AuthProvider>();
    final transactionProvider = context.read<TransactionProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    
    if (authProvider.token != null && authProvider.token!.isNotEmpty) {
      provider.setToken(authProvider.token!);
      transactionProvider.setToken(authProvider.token!);
      dashboardProvider.setToken(authProvider.token!);
    }
    
    await provider.loadComptes(annee: '2026');
    await dashboardProvider.loadDashboard();
    await transactionProvider.loadTransactions();

    final comptes = provider.comptes;
    
    List<Map<String, dynamic>> engagementsList = [];
    List<Map<String, dynamic>> liquidationsList = [];
    
    engagementsList = transactionProvider.engagements;
    liquidationsList = transactionProvider.liquidations;
    
    if (engagementsList.isEmpty && comptes.isNotEmpty) {
      final now = DateTime.now();
      final dateFormatted = DateFormat('dd/MM/yyyy HH:mm').format(now);
      
      for (var compte in comptes) {
        final numCompte = compte['num_compte']?.toString() ?? '';
        final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
        final creditActuel = _toDouble(compte['credit_actuel']);
        final creditInitial = _toDouble(compte['credit_initial']);
        final taux = _toDouble(compte['taux_global'] ?? compte['taux']);
        final id = compte['id'] ?? 0;
        final montantEngage = creditInitial - creditActuel;
        
        _comptesData[numCompte] = {
          'id': id,
          'credit_initial': creditInitial,
          'credit_actuel': creditActuel,
          'taux': taux,
          'nom_compte': nomCompte,
          'region': compte['region']?.toString() ?? '',
          'annee': compte['annee']?.toString() ?? '2026',
        };
        
        final tauxEngagement = creditInitial > 0 ? (montantEngage / creditInitial) * 100 : 0;
        final engId = 'ENG-2026-${id.toString().padLeft(4, '0')}';
        
        final engagement = {
          'id': engId,
          'date': dateFormatted,
          'compte': numCompte,
          'nom_compte': nomCompte,
          'montant': montantEngage,
          'statut': 'en_attente',
          'date_validation': dateFormatted,
          'taux_engagement': tauxEngagement,
          'credit_initial': creditInitial,
          'credit_actuel': creditActuel,
          'montant_liquide': 0,
        };
        engagementsList.add(engagement);
        
        final liqId = 'LIQ-2026-${id.toString().padLeft(4, '0')}';
        
        final liquidation = {
          'id': liqId,
          'date': dateFormatted,
          'compte': numCompte,
          'nom_compte': nomCompte,
          'montant': 0,
          'statut': 'en_attente',
          'date_validation': dateFormatted,
          'taux_liquidation': 0,
          'credit_initial': creditInitial,
          'credit_actuel': creditActuel,
          'montant_a_liquider': montantEngage,
        };
        liquidationsList.add(liquidation);
      }
      
      transactionProvider.setEngagements(engagementsList);
      transactionProvider.setLiquidations(liquidationsList);
    } else {
      for (var compte in comptes) {
        final numCompte = compte['num_compte']?.toString() ?? '';
        final creditInitial = _toDouble(compte['credit_initial']);
        final creditActuel = _toDouble(compte['credit_actuel']);
        final taux = _toDouble(compte['taux_global'] ?? compte['taux']);
        final id = compte['id'] ?? 0;
        
        _comptesData[numCompte] = {
          'id': id,
          'credit_initial': creditInitial,
          'credit_actuel': creditActuel,
          'taux': taux,
          'nom_compte': compte['nom_compte']?.toString() ?? 'Sans nom',
          'region': compte['region']?.toString() ?? '',
          'annee': compte['annee']?.toString() ?? '2026',
        };
      }
    }
    
    // Calcul des taux globaux
    double totalEngage = 0.0;
    double totalCreditInitial = 0.0;

    for (var eng in engagementsList) {
      totalEngage += _toDouble(eng['montant']);
      totalCreditInitial += _toDouble(eng['credit_initial']);
    }

    _tauxEngagementGlobal = totalCreditInitial > 0 ? (totalEngage / totalCreditInitial) * 100 : 0.0;
    
    double totalMontantLiquide = 0.0;
    double totalMontantALiquider = 0.0;
    
    for (var liq in liquidationsList) {
      totalMontantLiquide += _toDouble(liq['montant']);
      totalMontantALiquider += _toDouble(liq['montant_a_liquider']);
    }
    
    _tauxLiquidationGlobal = totalMontantALiquider > 0 ? (totalMontantLiquide / totalMontantALiquider) * 100 : 0.0;
    
    setState(() {
      _compteList = comptes.map((compte) {
        final numCompte = compte['num_compte']?.toString() ?? 'N/A';
        final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
        return '$numCompte - $nomCompte';
      }).toList();

      if (_compteList.isNotEmpty) {
        _selectedCompte = _compteList.first.split(' - ')[0];
      }

      _engagements = engagementsList;
      _liquidations = liquidationsList;
    });
    
    transactionProvider.setEngagements(engagementsList);
    transactionProvider.setLiquidations(liquidationsList);
  }

  // ✅ MÉTHODE POUR OBTENIR LA COULEUR DU STATUT
  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'validé':
        return vertClair;
      case 'vérifier':
        return principal;
      case 'en_attente':
        return warning;
      case 'refusé':
      case 'rejeté':
        return danger;
      default:
        return texteSecondaire;
    }
  }

  // ✅ MÉTHODE POUR OBTENIR LA COULEUR DE FOND DU STATUT
  Color _getStatutBgColor(String statut) {
    switch (statut) {
      case 'validé':
        return vertValide;
      case 'vérifier':
        return bleuEnCours;
      case 'en_attente':
        return orangeAttente;
      case 'refusé':
      case 'rejeté':
        return rougeRejete;
      default:
        return Colors.grey.shade100;
    }
  }

  // ✅ MÉTHODE POUR OBTENIR LE LIBELLÉ DU STATUT
  String _getStatutLabel(String statut) {
    switch (statut) {
      case 'validé':
        return 'Validé';
      case 'vérifier':
        return 'En cours';
      case 'en_attente':
        return 'En attente';
      case 'refusé':
      case 'rejeté':
        return 'Rejeté';
      default:
        return statut;
    }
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

  String _formatAmount(double amount) {
    return NumberFormat('#,##0', 'fr_FR').format(amount) + ' Ar';
  }

  String _formatDateTime(String dateStr) {
    try {
      if (dateStr.contains(':')) {
        return dateStr;
      }
      return '$dateStr ${DateFormat('HH:mm').format(DateTime.now())}';
    } catch (e) {
      return dateStr;
    }
  }

  Future<void> _refreshAllData() async {
    final provider = context.read<CompteProvider>();
    final authProvider = context.read<AuthProvider>();
    final transactionProvider = context.read<TransactionProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    
    if (authProvider.token != null && authProvider.token!.isNotEmpty) {
      provider.setToken(authProvider.token!);
      transactionProvider.setToken(authProvider.token!);
      dashboardProvider.setToken(authProvider.token!);
    }
    
    await provider.loadComptes(annee: '2026');
    await transactionProvider.loadTransactions();
    await dashboardProvider.loadDashboard();
    
    _engagements = transactionProvider.engagements;
    _liquidations = transactionProvider.liquidations;
    
    double totalEngage = 0.0;
    double totalCreditInitial = 0.0;
    for (var eng in _engagements) {
      totalEngage += _toDouble(eng['montant']);
      totalCreditInitial += _toDouble(eng['credit_initial']);
    }
    _tauxEngagementGlobal = totalCreditInitial > 0 ? (totalEngage / totalCreditInitial) * 100 : 0.0;
    
    double totalMontantLiquide = 0.0;
    double totalMontantALiquider = 0.0;
    for (var liq in _liquidations) {
      totalMontantLiquide += _toDouble(liq['montant']);
      totalMontantALiquider += _toDouble(liq['montant_a_liquider']);
    }
    _tauxLiquidationGlobal = totalMontantALiquider > 0 ? (totalMontantLiquide / totalMontantALiquider) * 100 : 0.0;
    
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: headerBg,
        elevation: 0,
        // ✅ Flèche supprimée - Title uniquement
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.swap_horiz_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Opérations budgétaires',
              style: TextStyle(
                fontSize: isSmallScreen ? 18 : 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: const [],
      ),
      body: Column(
        children: [
          // ✅ BARRE DE RECHERCHE + FILTRES
          _buildSearchAndFilterBar(isSmallScreen),
          _buildToggleButtons(isSmallScreen),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _selectedTabIndex == 0
                  ? _buildEngagementContent(isSmallScreen)
                  : _buildLiquidationContent(isSmallScreen),
            ),
          ),
          _buildCustomFooter(isSmallScreen),
        ],
      ),
    );
  }

  // ============================================================
  // SEARCH + FILTER BAR
  // ============================================================
  Widget _buildSearchAndFilterBar(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Column(
        children: [
          // ✅ Barre de recherche
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: blanc,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                Icon(Icons.search, color: texteSecondaire, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _rechercheController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher par référence, compte ou libellé...',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: texteSecondaire,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    style: const TextStyle(fontSize: 14, color: dominante),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                ),
                if (_rechercheController.text.isNotEmpty)
                  IconButton(
                    icon: Icon(Icons.clear, color: texteSecondaire, size: 18),
                    onPressed: () {
                      setState(() {
                        _rechercheController.clear();
                      });
                    },
                  ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // ✅ Filtre par statut
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statuts.map((statut) {
                final isSelected = _selectedStatut == statut;
                Color bgColor;
                Color textColor;
                
                switch (statut) {
                  case 'Validé':
                    bgColor = isSelected ? vertClair : vertValide;
                    textColor = isSelected ? Colors.white : vertClair;
                    break;
                  case 'En attente':
                    bgColor = isSelected ? warning : orangeAttente;
                    textColor = isSelected ? Colors.white : warning;
                    break;
                  case 'En cours':
                    bgColor = isSelected ? principal : bleuEnCours;
                    textColor = isSelected ? Colors.white : principal;
                    break;
                  case 'Rejeté':
                    bgColor = isSelected ? danger : rougeRejete;
                    textColor = isSelected ? Colors.white : danger;
                    break;
                  default:
                    bgColor = isSelected ? texteSecondaire : Colors.grey.shade100;
                    textColor = isSelected ? Colors.white : texteSecondaire;
                }
                
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedStatut = statut;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? textColor : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        statut,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    ),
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
  // TOGGLE BUTTONS
  // ============================================================
  Widget _buildToggleButtons(bool isSmallScreen) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: blanc,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTabIndex = 0;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedTabIndex == 0 ? blueColor : blanc,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _selectedTabIndex == 0 ? blueColor : borderColor,
                    width: _selectedTabIndex == 0 ? 2 : 1.5,
                  ),
                  boxShadow: _selectedTabIndex == 0
                      ? [
                          BoxShadow(
                            color: blueColor.withOpacity(0.25),
                            blurRadius: 8,
                            spreadRadius: 2,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      color: _selectedTabIndex == 0 ? Colors.white : blueColor,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Engagement',
                      style: TextStyle(
                        fontSize: isMobile ? 14 : 16,
                        fontWeight: FontWeight.w700,
                        color: _selectedTabIndex == 0 ? Colors.white : blueColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: _selectedTabIndex == 0 
                            ? Colors.white.withOpacity(0.2) 
                            : blueColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${_tauxEngagementGlobal.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 13,
                          fontWeight: FontWeight.w700,
                          color: _selectedTabIndex == 0 ? Colors.white : blueColor,
                        ),
                      ),
                    ),
                  ],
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
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedTabIndex == 1 ? greenColor : blanc,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _selectedTabIndex == 1 ? greenColor : borderColor,
                    width: _selectedTabIndex == 1 ? 2 : 1.5,
                  ),
                  boxShadow: _selectedTabIndex == 1
                      ? [
                          BoxShadow(
                            color: greenColor.withOpacity(0.25),
                            blurRadius: 8,
                            spreadRadius: 2,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.payments_rounded,
                      color: _selectedTabIndex == 1 ? Colors.white : greenColor,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Liquidation',
                      style: TextStyle(
                        fontSize: isMobile ? 14 : 16,
                        fontWeight: FontWeight.w700,
                        color: _selectedTabIndex == 1 ? Colors.white : greenColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: _selectedTabIndex == 1 
                            ? Colors.white.withOpacity(0.2) 
                            : greenColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${_tauxLiquidationGlobal.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 13,
                          fontWeight: FontWeight.w700,
                          color: _selectedTabIndex == 1 ? Colors.white : greenColor,
                        ),
                      ),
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

  // ============================================================
  // CONTENU ENGAGEMENT AVEC TIMELINE
  // ============================================================
  Widget _buildEngagementContent(bool isSmallScreen) {
    final searchQuery = _rechercheController.text.toLowerCase();
    
    // Filtrer par statut
    List<Map<String, dynamic>> filtered = _engagements;
    if (_selectedStatut != 'Tous') {
      filtered = filtered.where((eng) {
        final statut = eng['statut']?.toString() ?? '';
        if (_selectedStatut == 'Validé') return statut == 'validé' || statut == 'approuve';
        if (_selectedStatut == 'En attente') return statut == 'en_attente';
        if (_selectedStatut == 'En cours') return statut == 'vérifier';
        if (_selectedStatut == 'Rejeté') return statut == 'rejeté' || statut == 'refusé';
        return true;
      }).toList();
    }
    
    // Filtrer par recherche
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((eng) {
        final id = eng['id']?.toString()?.toLowerCase() ?? '';
        final compte = eng['compte']?.toString()?.toLowerCase() ?? '';
        final nomCompte = eng['nom_compte']?.toString()?.toLowerCase() ?? '';
        return id.contains(searchQuery) ||
            compte.contains(searchQuery) ||
            nomCompte.contains(searchQuery);
      }).toList();
    }

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: texteSecondaire),
            const SizedBox(height: 16),
            Text(
              'Aucun engagement trouvé',
              style: TextStyle(
                fontSize: 16,
                color: texteSecondaire,
              ),
            ),
          ],
        ),
      );
    }

    // ✅ VUE TIMELINE
    return ListView.builder(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final eng = filtered[index];
        return _buildTimelineCard(eng, isSmallScreen, index, filtered.length);
      },
    );
  }

  // ============================================================
  // TIMELINE CARD
  // ============================================================
  Widget _buildTimelineCard(Map<String, dynamic> eng, bool isSmallScreen, int index, int total) {
    final statut = eng['statut']?.toString() ?? 'en_attente';
    final statutColor = _getStatutColor(statut);
    final statutBgColor = _getStatutBgColor(statut);
    final statutLabel = _getStatutLabel(statut);
    final tauxEngagement = eng['taux_engagement']?.toDouble() ?? 0.0;
    final montantLiquide = _toDouble(eng['montant_liquide'] ?? 0);
    final montantEngage = _toDouble(eng['montant']);

    // Icône selon le statut
    IconData statutIcon;
    switch (statut) {
      case 'validé':
      case 'approuve':
        statutIcon = Icons.check_circle;
        break;
      case 'en_attente':
        statutIcon = Icons.hourglass_empty;
        break;
      case 'vérifier':
        statutIcon = Icons.autorenew;
        break;
      case 'rejeté':
      case 'refusé':
        statutIcon = Icons.cancel;
        break;
      default:
        statutIcon = Icons.circle;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ TIMELINE LINE
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: statutColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: statutColor.withOpacity(0.3),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    statutIcon,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
                if (index < total - 1)
                  Container(
                    width: 2,
                    height: 60,
                    color: borderColor,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // ✅ CONTENU DE LA CARTE
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: statutBgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: statutColor.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: blueColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: blueColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'ENG',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 11 : 13,
                            fontWeight: FontWeight.w700,
                            color: blueColor,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statutBgColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: statutColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              statutIcon,
                              color: statutColor,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              statutLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: statutColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'Date: ',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 12 : 13,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _formatDateTime(eng['date'] ?? ''),
                        style: TextStyle(
                          fontSize: isSmallScreen ? 12 : 13,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'Compte: ',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 12 : 13,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        eng['compte'] ?? '',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 12 : 13,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    eng['nom_compte'] ?? '',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 13 : 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Montant engagé: ${_formatAmount(montantEngage)}',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 15,
                              fontWeight: FontWeight.bold,
                              color: dominante,
                            ),
                          ),
                          if (montantLiquide > 0)
                            Text(
                              'Montant liquidé: ${_formatAmount(montantLiquide)}',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 12 : 13,
                                color: vertClair,
                              ),
                            ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: blueColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${tauxEngagement.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: blueColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          _showDetailEngagementDialog(eng);
                        },
                        icon: Icon(
                          Icons.visibility,
                          color: principal,
                          size: 18,
                        ),
                        label: Text(
                          'Détails',
                          style: TextStyle(
                            color: principal,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LIQUIDATION CONTENT
  // ============================================================
  Widget _buildLiquidationContent(bool isSmallScreen) {
    final searchQuery = _rechercheController.text.toLowerCase();
    
    // Filtrer par statut
    List<Map<String, dynamic>> filtered = _liquidations;
    if (_selectedStatut != 'Tous') {
      filtered = filtered.where((liq) {
        final statut = liq['statut']?.toString() ?? '';
        if (_selectedStatut == 'Validé') return statut == 'validé' || statut == 'approuve';
        if (_selectedStatut == 'En attente') return statut == 'en_attente';
        if (_selectedStatut == 'En cours') return statut == 'vérifier';
        if (_selectedStatut == 'Rejeté') return statut == 'rejeté' || statut == 'refusé';
        return true;
      }).toList();
    }
    
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((liq) {
        final id = liq['id']?.toString()?.toLowerCase() ?? '';
        final compte = liq['compte']?.toString()?.toLowerCase() ?? '';
        final nomCompte = liq['nom_compte']?.toString()?.toLowerCase() ?? '';
        return id.contains(searchQuery) ||
            compte.contains(searchQuery) ||
            nomCompte.contains(searchQuery);
      }).toList();
    }

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: texteSecondaire),
            const SizedBox(height: 16),
            Text(
              'Aucune liquidation trouvée',
              style: TextStyle(
                fontSize: 16,
                color: texteSecondaire,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final liq = filtered[index];
        return _buildLiquidationCard(liq, isSmallScreen);
      },
    );
  }

  // ============================================================
  // LIQUIDATION CARD
  // ============================================================
  Widget _buildLiquidationCard(Map<String, dynamic> liq, bool isSmallScreen) {
    final statut = liq['statut']?.toString() ?? 'en_attente';
    final statutColor = _getStatutColor(statut);
    final statutBgColor = _getStatutBgColor(statut);
    final statutLabel = _getStatutLabel(statut);
    final tauxLiquidation = liq['taux_liquidation']?.toDouble() ?? 0.0;
    final montantALiquider = _toDouble(liq['montant_a_liquider'] ?? 0);
    final montantLiquide = _toDouble(liq['montant'] ?? 0);

    IconData statutIcon;
    switch (statut) {
      case 'validé':
      case 'approuve':
        statutIcon = Icons.check_circle;
        break;
      case 'en_attente':
        statutIcon = Icons.hourglass_empty;
        break;
      case 'vérifier':
        statutIcon = Icons.autorenew;
        break;
      case 'rejeté':
      case 'refusé':
        statutIcon = Icons.cancel;
        break;
      default:
        statutIcon = Icons.circle;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: statutBgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statutColor.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: greenColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: greenColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  'LIQ',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : 13,
                    fontWeight: FontWeight.w700,
                    color: greenColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statutBgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: statutColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      statutIcon,
                      color: statutColor,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      statutLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statutColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'Date: ',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                _formatDateTime(liq['date'] ?? ''),
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                'Compte: ',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                liq['compte'] ?? '',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            liq['nom_compte'] ?? '',
            style: TextStyle(
              fontSize: isSmallScreen ? 13 : 14,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Montant liquidé: ${_formatAmount(montantLiquide)}',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 15,
                      fontWeight: FontWeight.bold,
                      color: dominante,
                    ),
                  ),
                  if (montantALiquider > 0)
                    Text(
                      'Reste à liquider: ${_formatAmount(montantALiquider - montantLiquide)}',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 12 : 13,
                        color: warning,
                      ),
                    ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: greenColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${tauxLiquidation.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: greenColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  _showDetailLiquidationDialog(liq);
                },
                icon: Icon(
                  Icons.visibility,
                  color: principal,
                  size: 18,
                ),
                label: Text(
                  'Détails',
                  style: TextStyle(
                    color: principal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DETAIL DIALOGS (inchangés)
  // ============================================================
  void _showDetailEngagementDialog(Map<String, dynamic> eng) {
    final statutColor = _getStatutColor(eng['statut']);
    final statutBgColor = _getStatutBgColor(eng['statut']);
    final tauxEngagement = eng['taux_engagement']?.toDouble() ?? 0.0;
    final bool estValide = eng['statut'] == 'validé';
    final bool estRejete = eng['statut'] == 'rejeté' || eng['statut'] == 'refusé';
    final montantLiquide = _toDouble(eng['montant_liquide'] ?? 0);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: background,
        child: Container(
          padding: const EdgeInsets.all(20),
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: estValide ? vertClair.withOpacity(0.1) : 
                              estRejete ? danger.withOpacity(0.1) : warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      estValide ? Icons.check_circle : 
                      estRejete ? Icons.cancel : Icons.pending,
                      color: estValide ? vertClair : 
                             estRejete ? danger : warning,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      estValide ? 'Engagement validé' : 
                      estRejete ? 'Engagement rejeté' : 'Détail de l\'engagement',
                      style: TextStyle(
                        color: dominante,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statutBgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: statutColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _getStatutLabel(eng['statut']),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: statutColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: blueColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: blueColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Taux: ${tauxEngagement.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: blueColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: Column(
                  children: [
                    _buildDetailRow('Référence :', eng['id'] ?? 'ENG-2026-0001', color: Colors.black87),
                    const Divider(height: 10, color: borderColor),
                    _buildDetailRow('Date :', _formatDateTime(eng['date'] ?? ''), color: Colors.black87),
                    const Divider(height: 10, color: borderColor),
                    _buildDetailRow('Compte :', eng['compte'] ?? '', color: Colors.black87),
                    const Divider(height: 10, color: borderColor),
                    _buildDetailRow('Libellé :', eng['nom_compte'] ?? '', color: Colors.black87),
                    const Divider(height: 10, color: borderColor),
                    _buildDetailRow('Montant engagé :', _formatAmount(eng['montant']?.toDouble() ?? 0), color: blueColor, isMontant: true),
                    const Divider(height: 10, color: borderColor),
                    _buildDetailRow('Montant liquidé :', _formatAmount(montantLiquide), color: vertClair, isMontant: true),
                    const Divider(height: 10, color: borderColor),
                    _buildDetailRow('Reste à liquider :', _formatAmount((eng['montant']?.toDouble() ?? 0) - montantLiquide), color: warning, isMontant: true),
                    const Divider(height: 10, color: borderColor),
                    _buildDetailRow('Date de validation :', _formatDateTime(eng['date_validation'] ?? '-'), color: Colors.black87),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      final transactionProvider = context.read<TransactionProvider>();
                      final success = await transactionProvider.updateEngagementStatut(
                        eng['id'] ?? '',
                        'rejeté'
                      );
                      Navigator.pop(context);
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('❌ Engagement rejeté !'),
                            backgroundColor: danger,
                            duration: Duration(seconds: 2),
                          ),
                        );
                        await _loadComptes();
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: danger,
                      side: BorderSide(color: danger, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                    child: Text(
                      'Rejeter',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (!estValide && !estRejete)
                    ElevatedButton(
                      onPressed: () async {
                        final transactionProvider = context.read<TransactionProvider>();
                        final success = await transactionProvider.updateEngagementStatut(
                          eng['id'] ?? '',
                          'validé'
                        );
                        Navigator.pop(context);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✅ Engagement validé avec succès !'),
                              backgroundColor: vertClair,
                              duration: Duration(seconds: 2),
                            ),
                          );
                          await _loadComptes();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('❌ Erreur lors de la validation'),
                              backgroundColor: danger,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blueColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      child: const Text('Valider', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: borderColor, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    ),
                    child: Text(
                      'Fermer',
                      style: TextStyle(color: texteSecondaire, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetailLiquidationDialog(Map<String, dynamic> liq) {
    final statutColor = _getStatutColor(liq['statut']);
    final statutBgColor = _getStatutBgColor(liq['statut']);
    final bool estValide = liq['statut'] == 'validé';
    final bool estRejete = liq['statut'] == 'rejeté' || liq['statut'] == 'refusé';
    final double montantALiquider = _toDouble(liq['montant_a_liquider'] ?? 0);
    final double montantLiquideActuel = _toDouble(liq['montant'] ?? 0);
    final double resteALiquider = montantALiquider - montantLiquideActuel;
    
    final TextEditingController _montantLiquideController = TextEditingController();
    _montantLiquideController.text = resteALiquider.toString();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            backgroundColor: background,
            child: Container(
              padding: const EdgeInsets.all(20),
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: estValide ? vertClair.withOpacity(0.1) : 
                                  estRejete ? danger.withOpacity(0.1) : warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          estValide ? Icons.check_circle : 
                          estRejete ? Icons.cancel : Icons.pending,
                          color: estValide ? vertClair : 
                                 estRejete ? danger : warning,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          estValide ? 'Liquidation validée' : 
                          estRejete ? 'Liquidation rejetée' : 'Détail de la liquidation',
                          style: TextStyle(
                            color: dominante,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: statutBgColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: statutColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          _getStatutLabel(liq['statut']),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: statutColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: greenColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: greenColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          'Taux: ${liq['taux_liquidation']?.toStringAsFixed(1) ?? '0.0'}%',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: greenColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor, width: 1),
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow('Référence :', liq['id'] ?? 'LIQ-2026-0001', color: Colors.black87),
                        const Divider(height: 10, color: borderColor),
                        _buildDetailRow('Date :', _formatDateTime(liq['date'] ?? ''), color: Colors.black87),
                        const Divider(height: 10, color: borderColor),
                        _buildDetailRow('Compte :', liq['compte'] ?? '', color: Colors.black87),
                        const Divider(height: 10, color: borderColor),
                        _buildDetailRow('Libellé :', liq['nom_compte'] ?? '', color: Colors.black87),
                        const Divider(height: 10, color: borderColor),
                        _buildDetailRow('Montant à liquider :', _formatAmount(montantALiquider), color: dominante, isMontant: true),
                        const Divider(height: 10, color: borderColor),
                        _buildDetailRow('Montant déjà liquidé :', _formatAmount(montantLiquideActuel), color: vertClair, isMontant: true),
                        const Divider(height: 10, color: borderColor),
                        _buildDetailRow('Reste à liquider :', _formatAmount(resteALiquider), color: warning, isMontant: true),
                        const Divider(height: 10, color: borderColor),
                        _buildDetailRow('Date de validation :', _formatDateTime(liq['date_validation'] ?? '-'), color: Colors.black87),
                      ],
                    ),
                  ),
                  if (!estValide && !estRejete) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: greenColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: greenColor.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Montant à liquider',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: dominante,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _montantLiquideController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(fontSize: 16, color: Colors.black),
                            decoration: InputDecoration(
                              hintText: 'Entrez le montant à liquider',
                              prefixIcon: Icon(Icons.money_off, color: greenColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: borderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: greenColor, width: 2),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                            onChanged: (value) {
                              setStateDialog(() {});
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () async {
                          try {
                            final transactionProvider = context.read<TransactionProvider>();
                            final success = await transactionProvider.updateLiquidationStatut(
                              liq['id'] ?? '',
                              'rejeté'
                            );
                            Navigator.pop(context);
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('❌ Liquidation rejetée !'),
                                  backgroundColor: danger,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              await _loadComptes();
                            }
                          } catch (e) {
                            print('❌ Erreur rejet liquidation: $e');
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('❌ Erreur lors du rejet'),
                                backgroundColor: danger,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: danger,
                          side: BorderSide(color: danger, width: 2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: Text(
                          'Rejeter',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (!estValide && !estRejete)
                        ElevatedButton(
                          onPressed: () async {
                            final montantSaisi = double.tryParse(_montantLiquideController.text.replaceAll(',', '.')) ?? 0;
                            if (montantSaisi <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Veuillez entrer un montant valide'),
                                  backgroundColor: warning,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              return;
                            }
                            
                            if (montantSaisi > montantALiquider) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Le montant ne peut pas dépasser ${_formatAmount(montantALiquider)}'),
                                  backgroundColor: danger,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              return;
                            }
                            
                            final transactionProvider = context.read<TransactionProvider>();
                            final dashboardProvider = context.read<DashboardProvider>();
                            final nouveauMontantLiquide = montantLiquideActuel + montantSaisi;
                            final nouveauTaux = montantALiquider > 0 ? (nouveauMontantLiquide / montantALiquider) * 100 : 0.0;
                            
                            final success = await transactionProvider.updateLiquidationMontant(
                              liq['id'] ?? '',
                              nouveauMontantLiquide,
                              nouveauTaux
                            );
                            
                            await transactionProvider.updateEngagementMontantLiquide(
                              liq['compte'] ?? '',
                              nouveauMontantLiquide
                            );
                            
                            await dashboardProvider.loadDashboard();
                            
                            Navigator.pop(context);
                            
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('✅ ${_formatAmount(montantSaisi)} liquidé avec succès !'),
                                  backgroundColor: vertClair,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              await _refreshAllData();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('❌ Erreur lors de la liquidation'),
                                  backgroundColor: danger,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: greenColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          ),
                          child: const Text('Liquider', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: borderColor, width: 2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: Text(
                          'Fermer',
                          style: TextStyle(color: texteSecondaire, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isMontant = false, Color color = Colors.black87}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: color,
                fontWeight: isMontant ? FontWeight.bold : FontWeight.normal,
              ),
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
        selectedItemColor: principal,
        unselectedItemColor: Colors.black,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: isSmallScreen ? 11 : 13,
          color: principal,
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
            // déjà sur Transactions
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
        ],
      ),
    );
  }
}