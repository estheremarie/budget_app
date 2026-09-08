// lib/screens/comptes_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/compte_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/transaction_provider.dart';
import 'transactions_screen.dart' as transactions;
import 'home_screen.dart';

class ComptesScreen extends StatefulWidget {
  const ComptesScreen({super.key});

  @override
  State<ComptesScreen> createState() => _ComptesScreenState();
}

class _ComptesScreenState extends State<ComptesScreen>
    with SingleTickerProviderStateMixin {
  // ✅ COULEURS
  static const Color primaryText = Color(0xFF17324D);
  static const Color secondaryText = Color(0xFF6B7280);
  static const Color bgColor = Color(0xFFF7F9FC);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFDDE5EC);
  static const Color blueColor = Color(0xFF1976D2);
  static const Color turquoiseColor = Color(0xFF12877D);
  static const Color dangerColor = Color(0xFFE5484D);
  static const Color headerBg = Color(0xFF12324A);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color borderColor = Color(0xFFE2E8F0);
  static const Color successColor = Color(0xFF0F766E);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color purpleColor = Color(0xFF7C4DCC);
  static const Color orangeColor = Color(0xFFF2A900);
  static const Color greenColor = Color(0xFF159A6C);
  static const Color dropdownBg = Color(0xFFF7F9FC);

  String _selectedAnnee = '2026';
  final List<String> _annees = ['2026', '2025', '2024', '2023', '2022'];
  String _selectedStatut = 'Tous';
  final List<String> _statuts = ['Tous', 'Actif', 'Inactif', 'En attente'];

  final TextEditingController _numController = TextEditingController();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _creditInitialController = TextEditingController();
  final TextEditingController _creditActuelController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _editNumController = TextEditingController();
  final TextEditingController _editNomController = TextEditingController();
  final TextEditingController _editCreditInitialController = TextEditingController();
  final TextEditingController _editCreditActuelController = TextEditingController();
  final TextEditingController _editTauxController = TextEditingController();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _footerIndex = 1;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  String _searchQuery = '';
  bool _isLoading = true;

  // Données pour les cartes
  double _totalEngage = 0.0;
  double _tauxEngagement = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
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
    _numController.dispose();
    _nomController.dispose();
    _creditInitialController.dispose();
    _creditActuelController.dispose();
    _editNumController.dispose();
    _editNomController.dispose();
    _editCreditInitialController.dispose();
    _editCreditActuelController.dispose();
    _editTauxController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final provider = context.read<CompteProvider>();
    final authProvider = context.read<AuthProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final transactionProvider = context.read<TransactionProvider>();
    
    if (authProvider.token != null && authProvider.token!.isNotEmpty) {
      provider.setToken(authProvider.token!);
      dashboardProvider.setToken(authProvider.token!);
      transactionProvider.setToken(authProvider.token!);
    }
    
    await provider.loadComptes(annee: _selectedAnnee);
    await provider.loadStats();
    await dashboardProvider.loadDashboard();
    await transactionProvider.loadTransactions();

    // Calculer les totaux
    _totalEngage = 0.0;
    for (var eng in transactionProvider.engagements) {
      _totalEngage += _toDouble(eng['montant']);
    }
    
    double totalCreditInitial = 0.0;
    for (var compte in provider.comptes) {
      totalCreditInitial += _toDouble(compte['credit_initial']);
    }
    _tauxEngagement = totalCreditInitial > 0 ? (_totalEngage / totalCreditInitial) * 100 : 0.0;
    
    setState(() => _isLoading = false);
    if (mounted) {
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CompteProvider>();
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final isDesktop = MediaQuery.of(context).size.width > 1200;

    int nombreComptes = provider.comptes.length;
    double totalCreditActuel = 0;
    for (var compte in provider.comptes) {
      totalCreditActuel += _toDouble(compte['credit_actuel']);
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: bgColor,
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
                Icons.account_balance_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Comptes budgétaires',
              style: TextStyle(
                fontSize: isSmallScreen ? 18 : 22,
                fontWeight: FontWeight.bold,
                color: textWhite,
              ),
            ),
          ],
        ),
        actions: [
          // ✅ Bouton Ajouter
          GestureDetector(
            onTap: () {
              _showInitialiserDialog();
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: blueColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: textWhite.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.add,
                color: textWhite,
                size: 24,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ✅ BARRE DE FILTRE (Exercice + Statut)
          _buildFilterBar(isSmallScreen),
          
          // ✅ BARRE DE RECHERCHE (en dessous du header)
          _buildSearchBar(isSmallScreen, isDesktop),
          
          // ✅ BARRE DE PROGRESSION
          _buildProgressBar(),
          
          // ✅ 4 CARTES DE STATISTIQUES
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _buildStatsGrid(isSmallScreen, nombreComptes, totalCreditActuel),
          ),
          
          // ✅ TABLEAU DES COMPTES
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: blueColor,
                    ),
                  )
                : provider.comptes.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.account_balance,
                                size: 64, color: secondaryText),
                            SizedBox(height: 16),
                            Text(
                              'Aucun compte trouvé',
                              style: TextStyle(
                                fontSize: 18,
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ),
                      )
                    : FadeTransition(
                        opacity: _fadeAnimation,
                        child: isSmallScreen
                            ? _buildMobileList(provider.comptes)
                            : _buildDesktopTable(provider.comptes),
                      ),
          ),
          _buildCustomFooter(isSmallScreen),
        ],
      ),
    );
  }

  // ============================================================
  // FILTER BAR - Exercice + Statut
  // ============================================================
  Widget _buildFilterBar(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          // ✅ Filtre Exercice
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: dropdownBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: primaryText.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedAnnee,
                isDense: true,
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  fontWeight: FontWeight.w600,
                  color: primaryText,
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: primaryText,
                  size: isSmallScreen ? 18 : 22,
                ),
                items: _annees.map((String annee) {
                  return DropdownMenuItem<String>(
                    value: annee,
                    child: Text(
                      'Exercice $annee',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 12 : 14,
                        color: primaryText,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedAnnee = newValue;
                    });
                    _loadData();
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          // ✅ Filtre Statut
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: dropdownBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: primaryText.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedStatut,
                isDense: true,
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  fontWeight: FontWeight.w600,
                  color: primaryText,
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: primaryText,
                  size: isSmallScreen ? 18 : 22,
                ),
                items: _statuts.map((String statut) {
                  return DropdownMenuItem<String>(
                    value: statut,
                    child: Text(
                      'Statut: $statut',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 12 : 14,
                        color: primaryText,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedStatut = newValue;
                    });
                  }
                },
              ),
            ),
          ),
          const Spacer(),
          // ✅ Indicateur de filtre
          if (_selectedStatut != 'Tous' || _searchQuery.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: blueColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: blueColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_alt,
                    color: blueColor,
                    size: isSmallScreen ? 12 : 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Filtré',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 10 : 12,
                      color: blueColor,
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
  // SEARCH BAR - En dessous du header
  // ============================================================
  Widget _buildSearchBar(bool isSmallScreen, bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cardBorder, width: 1.5),
        ),
        child: Row(
          children: [
            const SizedBox(width: 10),
            Icon(Icons.search, color: secondaryText, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: isDesktop ? 'Rechercher un compte...' : 'Rechercher...',
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: secondaryText,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
                style: const TextStyle(fontSize: 14, color: primaryText),
              ),
            ),
            if (_searchQuery.isNotEmpty)
              IconButton(
                icon: Icon(Icons.clear, color: secondaryText, size: 18),
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                  });
                },
              ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PROGRESS BAR
  // ============================================================
  Widget _buildProgressBar() {
    final progress = _tauxEngagement / 100;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Taux d\'engagement global',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: primaryText,
                ),
              ),
              Text(
                '${_tauxEngagement.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _tauxEngagement > 50 ? successColor : warningColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress > 0 ? progress : 0.01,
              backgroundColor: borderColor,
              color: _tauxEngagement > 75 ? successColor : 
                     _tauxEngagement > 50 ? blueColor : warningColor,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATS GRID - 4 cartes
  // ============================================================
  Widget _buildStatsGrid(bool isSmallScreen, int nombreComptes, double totalCreditActuel) {
    return GridView.count(
      crossAxisCount: isSmallScreen ? 2 : 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.0,
      children: [
        _buildStatCard(
          title: 'Nombre de comptes',
          value: '$nombreComptes',
          icon: Icons.account_balance,
          color: turquoiseColor,
        ),
        _buildStatCard(
          title: 'Crédit actuel total',
          value: _formatAmount(totalCreditActuel),
          icon: Icons.money_off,
          color: blueColor,
        ),
        _buildStatCard(
          title: 'Montant engagé',
          value: _formatAmount(_totalEngage),
          icon: Icons.trending_up,
          color: orangeColor,
        ),
        _buildStatCard(
          title: "Taux d'engagement",
          value: '${_tauxEngagement.toStringAsFixed(1)}%',
          icon: Icons.percent,
          color: purpleColor,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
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
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10,
                    color: secondaryText,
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
  // FOOTER (Mobile seulement)
  // ============================================================
  Widget _buildCustomFooter(bool isSmallScreen) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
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
        backgroundColor: cardBg,
        selectedItemColor: blueColor,
        unselectedItemColor: secondaryText,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: isSmallScreen ? 11 : 13,
          color: blueColor,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: isSmallScreen ? 11 : 13,
          color: secondaryText,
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
            // Ne rien faire (déjà sur Comptes)
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const transactions.TransactionsScreen(),
              ),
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
        ],
      ),
    );
  }

  // ============================================================
  // TABLE DESKTOP
  // ============================================================
  Widget _buildDesktopTable(List<Map<String, dynamic>> comptes) {
    final filteredComptes = _searchQuery.isEmpty
        ? comptes
        : comptes.where((compte) {
            final numCompte = compte['num_compte']?.toString()?.toLowerCase() ?? '';
            final nomCompte = compte['nom_compte']?.toString()?.toLowerCase() ?? '';
            return numCompte.contains(_searchQuery) || 
                   nomCompte.contains(_searchQuery);
          }).toList();

    if (filteredComptes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: secondaryText),
            const SizedBox(height: 16),
            Text(
              'Aucun compte trouvé',
              style: TextStyle(fontSize: 16, color: secondaryText),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cardBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 16,
          headingRowColor: MaterialStateProperty.resolveWith(
            (states) => blueColor.withOpacity(0.08),
          ),
          headingTextStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            color: primaryText,
            fontSize: 14,
          ),
          dataRowColor: MaterialStateProperty.resolveWith(
            (states) => cardBg,
          ),
          columns: const [
            DataColumn(label: Text('Numéro',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text('Compte',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text('Crédit initial',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text('Crédit actuel',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text("Taux d'exécution",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text('Actions',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
          ],
          rows: filteredComptes.asMap().entries.map((entry) {
            final index = entry.key;
            final compte = entry.value;
            final int id = compte['id'] ?? index + 1;

            final String numCompte = compte['num_compte']?.toString() ??
                compte['num']?.toString() ??
                'N/A';
            final String nomCompte = compte['nom_compte']?.toString() ??
                compte['nom']?.toString() ??
                'Sans nom';
            final double creditInitial = _toDouble(compte['credit_initial']);
            final double creditActuel = _toDouble(compte['credit_actuel']);
            final double taux = _toDouble(compte['taux_global'] ?? compte['taux']);

            Color tauxColor;
            if (taux >= 75) {
              tauxColor = greenColor;
            } else if (taux >= 50) {
              tauxColor = orangeColor;
            } else if (taux >= 25) {
              tauxColor = blueColor;
            } else {
              tauxColor = dangerColor;
            }

            return DataRow(
              color: MaterialStateProperty.resolveWith(
                (states) => index % 2 == 0
                    ? bgColor
                    : cardBg,
              ),
              cells: [
                DataCell(
                  Text(
                    numCompte,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: primaryText,
                      fontSize: 14,
                    ),
                  ),
                ),
                DataCell(Text(
                  nomCompte,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: primaryText,
                    fontSize: 14,
                  ),
                )),
                DataCell(Text(
                  _formatAmount(creditInitial),
                  style: const TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                )),
                DataCell(Text(
                  _formatAmount(creditActuel),
                  style: const TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                )),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tauxColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${taux.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textWhite,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildActionButton(
                        Icons.trending_up,
                        textWhite,
                        blueColor,
                        () => _showDetailCompteDialog(compte),
                        tooltip: 'Voir les détails du compte',
                      ),
                      const SizedBox(width: 4),
                      _buildActionButton(
                        Icons.edit,
                        textWhite,
                        blueColor,
                        () => _showModifierDialog(compte),
                        tooltip: 'Modifier le compte',
                      ),
                      const SizedBox(width: 4),
                      _buildActionButton(
                        Icons.delete_outline,
                        textWhite,
                        dangerColor,
                        () => _showDeleteDialog(id, compte),
                        tooltip: 'Supprimer le compte',
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // ============================================================
  // LISTE MOBILE
  // ============================================================
  Widget _buildMobileList(List<Map<String, dynamic>> comptes) {
    final filteredComptes = _searchQuery.isEmpty
        ? comptes
        : comptes.where((compte) {
            final numCompte = compte['num_compte']?.toString()?.toLowerCase() ?? '';
            final nomCompte = compte['nom_compte']?.toString()?.toLowerCase() ?? '';
            return numCompte.contains(_searchQuery) || 
                   nomCompte.contains(_searchQuery);
          }).toList();

    if (filteredComptes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: secondaryText),
            const SizedBox(height: 16),
            Text(
              'Aucun compte trouvé',
              style: TextStyle(fontSize: 16, color: secondaryText),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: filteredComptes.length,
      itemBuilder: (context, index) {
        final compte = filteredComptes[index];
        final int id = compte['id'] ?? index + 1;

        final String numCompte = compte['num_compte']?.toString() ??
            compte['num']?.toString() ??
            'N/A';
        final String nomCompte = compte['nom_compte']?.toString() ??
            compte['nom']?.toString() ??
            'Sans nom';
        final double creditInitial = _toDouble(compte['credit_initial']);
        final double creditActuel = _toDouble(compte['credit_actuel']);
        final double taux = _toDouble(compte['taux_global'] ?? compte['taux']);

        Color tauxColor;
        if (taux >= 75) {
          tauxColor = greenColor;
        } else if (taux >= 50) {
          tauxColor = orangeColor;
        } else if (taux >= 25) {
          tauxColor = blueColor;
        } else {
          tauxColor = dangerColor;
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: cardBorder,
              width: 1,
            ),
          ),
          elevation: 2,
          child: Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: blueColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'N° $numCompte',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: textWhite,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: tauxColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${taux.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textWhite,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  nomCompte,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Crédit initial',
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                          Text(
                            _formatAmount(creditInitial),
                            style: const TextStyle(
                              color: primaryText,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Crédit actuel',
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                          Text(
                            _formatAmount(creditActuel),
                            style: const TextStyle(
                              color: primaryText,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _buildActionButton(
                      Icons.trending_up,
                      textWhite,
                      blueColor,
                      () => _showDetailCompteDialog(compte),
                      tooltip: 'Détails du compte',
                      small: true,
                    ),
                    const SizedBox(width: 4),
                    _buildActionButton(
                      Icons.edit,
                      textWhite,
                      blueColor,
                      () => _showModifierDialog(compte),
                      tooltip: 'Modifier',
                      small: true,
                    ),
                    const SizedBox(width: 4),
                    _buildActionButton(
                      Icons.delete_outline,
                      textWhite,
                      dangerColor,
                      () => _showDeleteDialog(id, compte),
                      tooltip: 'Supprimer',
                      small: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // MÉTHODES UTILITAIRES
  // ============================================================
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

  Widget _buildActionButton(IconData icon, Color iconColor, Color bgColor, VoidCallback onPressed,
      {bool small = false, String? tooltip}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: tooltip ?? '',
          child: Container(
            padding: EdgeInsets.all(small ? 6 : 8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: small ? 16 : 20,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // DIALOGUES (inchangés)
  // ============================================================
  void _showInitialiserDialog() {
    _numController.clear();
    _nomController.clear();
    _creditInitialController.clear();
    _creditActuelController.clear();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: bgColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: blueColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.account_balance_wallet,
                          color: textWhite, size: 28),
                    ),
                    const SizedBox(width: 16),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Initialiser un compte',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: primaryText),
                        ),
                        Text(
                          'Remplissez les informations ci-dessous',
                          style: TextStyle(
                              fontSize: 14, color: secondaryText),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 24, color: blueColor),
                _buildFormField(_numController, 'Numéro de compte', Icons.numbers,
                    hint: 'ex: 6561'),
                const SizedBox(height: 16),
                _buildFormField(_nomController, 'Nom du compte',
                    Icons.account_balance,
                    hint: 'ex: Frais de transport'),
                const SizedBox(height: 16),
                _buildFormField(
                    _creditInitialController, 'Crédit initial (Ar)',
                    Icons.attach_money,
                    hint: 'ex: 500000', isCurrency: true),
                const SizedBox(height: 16),
                _buildFormField(
                    _creditActuelController, 'Crédit actuel (Ar)',
                    Icons.money_off,
                    hint: 'ex: 325000', isCurrency: true),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: blueColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: blueColor.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: blueColor, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '💡 Les taux d\'exécution seront calculés automatiquement.',
                          style: TextStyle(
                            fontSize: 14,
                            color: secondaryText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: blueColor,
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                      ),
                      child: Text(
                        'Annuler',
                        style: TextStyle(
                          color: blueColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _submitNewCompte,
                      icon: const Icon(Icons.save, size: 18),
                      label: const Text('Initialiser'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blueColor,
                        foregroundColor: textWhite,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showModifierDialog(Map<String, dynamic> compte) {
    _editNumController.text = compte['num_compte']?.toString() ??
        compte['num']?.toString() ??
        '';
    _editNomController.text = compte['nom_compte']?.toString() ??
        compte['nom']?.toString() ??
        '';
    _editCreditInitialController.text =
        _toDouble(compte['credit_initial']).toString();
    _editCreditActuelController.text =
        _toDouble(compte['credit_actuel']).toString();
    _editTauxController.text =
        _toDouble(compte['taux_global'] ?? compte['taux']).toString();

    final int id = compte['id'] ?? 0;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: bgColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: blueColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.edit,
                        color: textWhite, size: 28),
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Modifier le compte',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: primaryText),
                      ),
                      Text(
                        'Mettez à jour les informations',
                        style: TextStyle(
                            fontSize: 14, color: secondaryText),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 24, color: blueColor),
              _buildFormField(_editNumController, 'Numéro de compte',
                  Icons.numbers,
                  hint: '', enabled: false),
              const SizedBox(height: 16),
              _buildFormField(_editNomController, 'Nom du compte',
                  Icons.account_balance,
                  hint: ''),
              const SizedBox(height: 16),
              _buildFormField(
                  _editCreditInitialController, 'Crédit initial (Ar)',
                  Icons.attach_money,
                  hint: '', isCurrency: true),
              const SizedBox(height: 16),
              _buildFormField(
                  _editCreditActuelController, 'Crédit actuel (Ar)',
                  Icons.money_off,
                  hint: '', isCurrency: true),
              const SizedBox(height: 16),
              _buildFormField(_editTauxController, "Taux d'exécution (%)",
                  Icons.percent,
                  hint: '', enabled: false),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: blueColor,
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                    ),
                    child: Text(
                      'Annuler',
                      style: TextStyle(
                        color: blueColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => _submitUpdateCompte(id),
                    icon: const Icon(Icons.save, size: 18),
                    label: const Text('Enregistrer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blueColor,
                      foregroundColor: textWhite,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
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

  void _showDeleteDialog(int id, Map<String, dynamic> compte) {
    final String numCompte = compte['num_compte']?.toString() ??
        compte['num']?.toString() ??
        '';
    final String nomCompte = compte['nom_compte']?.toString() ??
        compte['nom']?.toString() ??
        '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber, color: dangerColor, size: 28),
            const SizedBox(width: 8),
            const Text('Supprimer le compte',
                style: TextStyle(color: primaryText, fontSize: 18)),
          ],
        ),
        content: Text(
          'Voulez-vous vraiment supprimer le compte $numCompte - $nomCompte ?',
          style: const TextStyle(color: secondaryText, fontSize: 15),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: blueColor,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 10),
            ),
            child: Text(
              'Annuler',
              style: TextStyle(
                color: blueColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => _deleteCompte(id),
            style: ElevatedButton.styleFrom(
              backgroundColor: dangerColor,
              foregroundColor: textWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 10),
            ),
            child: const Text('Supprimer', style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _showDetailCompteDialog(Map<String, dynamic> compte) {
    final String numCompte = compte['num_compte']?.toString() ??
        compte['num']?.toString() ??
        'N/A';
    final String nomCompte = compte['nom_compte']?.toString() ??
        compte['nom']?.toString() ??
        'Sans nom';
    final double taux = _toDouble(compte['taux_global'] ?? compte['taux']);
    final double creditActuel = _toDouble(compte['credit_actuel']);
    final double creditInitial = _toDouble(compte['credit_initial']);

    Color tauxColor;
    if (taux >= 75) {
      tauxColor = greenColor;
    } else if (taux >= 50) {
      tauxColor = orangeColor;
    } else if (taux >= 25) {
      tauxColor = blueColor;
    } else {
      tauxColor = dangerColor;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.account_balance,
                color: blueColor, size: 28),
            const SizedBox(width: 8),
            const Text('Détail du Compte',
                style: TextStyle(
                  color: primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.numbers, color: blueColor, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Compte:',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '$numCompte - $nomCompte',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Divider(height: 12, color: cardBorder),
              Row(
                children: [
                  const Icon(Icons.percent, color: blueColor, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Taux d'exécution:",
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: tauxColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${taux.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: textWhite,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Divider(height: 12, color: cardBorder),
              Row(
                children: [
                  const Icon(Icons.attach_money, color: blueColor, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Crédit initial:',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      _formatAmount(creditInitial),
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Divider(height: 12, color: cardBorder),
              Row(
                children: [
                  const Icon(Icons.money_off, color: blueColor, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Crédit actuel:',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      _formatAmount(creditActuel),
                      style: TextStyle(
                        color: blueColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: blueColor,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 10),
            ),
            child: Text(
              'Fermer',
              style: TextStyle(
                color: blueColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? hint,
    bool isCurrency = false,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: isCurrency ? TextInputType.number : TextInputType.text,
      style: TextStyle(fontSize: 16, color: enabled ? primaryText : secondaryText),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14, color: secondaryText),
        labelStyle: TextStyle(fontSize: 14, color: secondaryText),
        prefixIcon: Icon(icon, color: blueColor, size: 24),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: blueColor, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: cardBorder),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        isDense: true,
        filled: true,
        fillColor: enabled ? cardBg : bgColor,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Ce champ est requis';
        }
        if (isCurrency) {
          if (double.tryParse(value) == null) {
            return 'Veuillez entrer un nombre valide';
          }
        }
        return null;
      },
    );
  }

  // ============================================================
  // SUBMIT
  // ============================================================
  Future<void> _submitNewCompte() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CompteProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final transactionProvider = context.read<TransactionProvider>();
    
    final success = await provider.createCompte({
      'num_compte': _numController.text,
      'nom_compte': _nomController.text,
      'credit_initial': double.parse(_creditInitialController.text),
      'credit_actuel': double.parse(_creditActuelController.text),
      'annee': _selectedAnnee,
      'region': 'Haute Matsiatra',
    });

    Navigator.pop(context);

    if (success) {
      final dateFormatted = DateFormat('dd/MM/yyyy').format(DateTime.now());
      final double creditInitial = double.parse(_creditInitialController.text);
      final double creditActuel = double.parse(_creditActuelController.text);
      final double montantEngage = creditInitial - creditActuel;
      
      await transactionProvider.createEngagement({
        'compte': _numController.text,
        'nom_compte': _nomController.text,
        'montant': montantEngage,
        'date': dateFormatted,
        'statut': 'en_attente',
        'date_validation': dateFormatted,
        'taux_engagement': creditInitial > 0 ? (montantEngage / creditInitial) * 100 : 0,
        'credit_initial': creditInitial,
        'credit_actuel': creditActuel,
        'montant_liquide': 0,
        'annee': _selectedAnnee,
      });
      
      await transactionProvider.createLiquidation({
        'compte': _numController.text,
        'nom_compte': _nomController.text,
        'montant': 0,
        'date': dateFormatted,
        'statut': 'en_attente',
        'date_validation': dateFormatted,
        'taux_liquidation': 0,
        'credit_initial': creditInitial,
        'credit_actuel': creditActuel,
        'montant_a_liquider': montantEngage,
        'annee': _selectedAnnee,
      });

      await dashboardProvider.loadDashboard();
      await dashboardProvider.refreshAllWithBackend(annee: _selectedAnnee);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Compte créé avec succès !'),
          backgroundColor: blueColor,
          duration: Duration(seconds: 3),
        ),
      );
      await _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erreur lors de la création'),
          backgroundColor: dangerColor,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _submitUpdateCompte(int id) async {
    final provider = context.read<CompteProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final transactionProvider = context.read<TransactionProvider>();

    final success = await provider.updateCompte(id, {
      'nom_compte': _editNomController.text,
      'credit_initial': double.parse(_editCreditInitialController.text),
      'credit_actuel': double.parse(_editCreditActuelController.text),
    });

    Navigator.pop(context);

    if (success) {
      final dateFormatted = DateFormat('dd/MM/yyyy').format(DateTime.now());
      final double creditInitial = double.parse(_editCreditInitialController.text);
      final double creditActuel = double.parse(_editCreditActuelController.text);
      final double montantEngage = creditInitial - creditActuel;
      
      await transactionProvider.updateEngagementByCompte(
        _editNumController.text,
        {
          'montant': montantEngage,
          'date': dateFormatted,
          'taux_engagement': creditInitial > 0 ? (montantEngage / creditInitial) * 100 : 0,
          'credit_initial': creditInitial,
          'credit_actuel': creditActuel,
          'annee': _selectedAnnee,
        }
      );
      
      await transactionProvider.updateLiquidationByCompte(
        _editNumController.text,
        {
          'credit_initial': creditInitial,
          'credit_actuel': creditActuel,
          'date': dateFormatted,
          'montant_a_liquider': montantEngage,
          'annee': _selectedAnnee,
        }
      );

      await dashboardProvider.loadDashboard();
      await dashboardProvider.refreshAllWithBackend(annee: _selectedAnnee);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Compte modifié avec succès !'),
          backgroundColor: blueColor,
          duration: Duration(seconds: 3),
        ),
      );
      await _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erreur lors de la modification'),
          backgroundColor: dangerColor,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _deleteCompte(int id) async {
    Navigator.pop(context);

    final provider = context.read<CompteProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final transactionProvider = context.read<TransactionProvider>();
    
    await transactionProvider.deleteEngagementByCompteId(id);
    await transactionProvider.deleteLiquidationByCompteId(id);
    
    final success = await provider.deleteCompte(id);

    if (success) {
      await dashboardProvider.loadDashboard();
      await dashboardProvider.refreshAllWithBackend(annee: _selectedAnnee);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Compte supprimé avec succès !'),
          backgroundColor: blueColor,
          duration: Duration(seconds: 2),
        ),
      );
      await _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erreur lors de la suppression'),
          backgroundColor: dangerColor,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  String _formatAmount(double amount) {
    return NumberFormat('#,##0', 'fr_FR').format(amount) + ' Ar';
  }
}