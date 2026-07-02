// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/compte_provider.dart';
import '../utils/constants.dart';
import '../widgets/sidebar.dart';
import 'comptes_screen.dart';
import 'transactions_screen.dart';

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

// DASHBOARD CONTENT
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
  
  final List<String> _annees = ['2022', '2023', '2024', '2025'];
  final List<String> _periodes = ['Mensuel', 'Trimestriel', 'Annuel'];
  final List<String> _mois = [
    'Tous les mois', 'Janvier', 'Fevrier', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Aout', 'Septembre', 'Octobre', 'Novembre', 'Decembre'
  ];
  final List<String> _comptes = ['Tous', '6561 - Frais de soins', '6562 - Transport', '6563 - Restauration'];

  final List<Map<String, dynamic>> _depensesData = [
    {'mois': 'Juin', 'montant': 45000, 'compte': '6561', 'nom': 'Frais de soins'},
    {'mois': 'Juil', 'montant': 52000, 'compte': '6562', 'nom': 'Frais de transport'},
    {'mois': 'Aout', 'montant': 38000, 'compte': '6563', 'nom': 'Frais de restauration'},
    {'mois': 'Sep', 'montant': 65000, 'compte': '6561', 'nom': 'Frais de soins'},
    {'mois': 'Oct', 'montant': 48000, 'compte': '6562', 'nom': 'Frais de transport'},
    {'mois': 'Nov', 'montant': 72000, 'compte': '6561', 'nom': 'Frais de soins'},
    {'mois': 'Dec', 'montant': 58000, 'compte': '6564', 'nom': 'Frais de formation'},
  ];

  // Variables pour les onglets Analyse & Performance
  int _analyseTabIndex = 0;
  final List<String> _analyseTabs = ['Analyse Comparative', 'Performance'];

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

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
                    _buildFilters(isSmallScreen),
                    const SizedBox(height: 16),
                    _buildStatCards(isSmallScreen),
                    const SizedBox(height: 16),
                    _buildChartSection(isSmallScreen),
                    const SizedBox(height: 16),
                    _buildExpenseDetail(isSmallScreen),
                    const SizedBox(height: 16),
                    // ✅ SECTION ANALYSE & PERFORMANCE
                    _buildAnalysePerformanceSection(isSmallScreen),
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
  // SECTION ANALYSE & PERFORMANCE
  // ============================================================
  Widget _buildAnalysePerformanceSection(bool isSmallScreen) {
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
          // Titre
          Row(
            children: [
              Icon(Icons.analytics, color: AppColors.vertPrincipal, size: 24),
              const SizedBox(width: 12),
              Text(
                'Analyse & Performance',
                style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // ✅ Onglets : Analyse Comparative | Performance
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildTabButton('Analyse Comparative', 0, isSmallScreen),
                _buildTabButton('Performance', 1, isSmallScreen),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          // Contenu selon l'onglet sélectionné
          _analyseTabIndex == 0 
              ? _buildAnalyseComparativeContent(isSmallScreen)
              : _buildPerformanceContent(isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index, bool isSmallScreen) {
    final isSelected = _analyseTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _analyseTabIndex = index;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 10 : 14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.vertPrincipal : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? [
              BoxShadow(
                color: AppColors.vertPrincipal.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ] : [],
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: isSmallScreen ? 12 : 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CONTENU ANALYSE COMPARATIVE
  // ============================================================
  Widget _buildAnalyseComparativeContent(bool isSmallScreen) {
    // Données de démonstration pour l'analyse comparative
    final List<Map<String, dynamic>> comptesAnalyse = [
      {'num_compte': '6561', 'nom_compte': 'Frais de soins medicaux', 'total': 175000, 'moyenne': 14583, 'part': 35.2},
      {'num_compte': '6562', 'nom_compte': 'Frais de transport', 'total': 130000, 'moyenne': 10833, 'part': 26.1},
      {'num_compte': '6563', 'nom_compte': 'Frais de restauration', 'total': 0, 'moyenne': 0, 'part': 0.0},
      {'num_compte': '6564', 'nom_compte': 'Frais de formation', 'total': 30000, 'moyenne': 2500, 'part': 6.0},
      {'num_compte': '6565', 'nom_compte': "Frais d'infrastructure", 'total': 190000, 'moyenne': 15833, 'part': 38.2},
    ];

    final totalGeneral = comptesAnalyse.fold(0, (sum, c) => sum + (c['total'] as int));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sous-titre
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.vertPrincipal.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '📊 Analyse Comparative des Comptes',
            style: TextStyle(
              fontSize: isSmallScreen ? 13 : 15,
              fontWeight: FontWeight.w600,
              color: AppColors.vertPrincipal,
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        // Tableau comparatif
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
              DataColumn(label: Text('N°', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Compte', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Total (Ar)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Moyenne (Ar)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Part (%)', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: comptesAnalyse.asMap().entries.map((entry) {
              final index = entry.key;
              final compte = entry.value;
              // ✅ CORRECTION ICI : ajout de parenthèses et conversion correcte
              final part = totalGeneral > 0 ? ((compte['total'] as int) / totalGeneral) * 100 : 0.0;

              return DataRow(
                color: MaterialStateProperty.resolveWith(
                  (states) => index % 2 == 0 ? Colors.grey.shade50 : Colors.white,
                ),
                cells: [
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.vertPrincipal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        compte['num_compte'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.vertPrincipal,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  DataCell(Text(compte['nom_compte'] as String)),
                  DataCell(Text('${(compte['total'] as int).toString()} Ar')),
                  DataCell(Text('${(compte['moyenne'] as int).toString()} Ar')),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: index == 0 ? AppColors.vertPrincipal : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${part.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: index == 0 ? Colors.white : AppColors.textPrimary,
                          fontSize: 11,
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
    );
  }

  // ============================================================
  // CONTENU PERFORMANCE
  // ============================================================
  Widget _buildPerformanceContent(bool isSmallScreen) {
    // Données de démonstration pour la performance
    final List<Map<String, dynamic>> performanceData = [
      {'mois': 'Jan', 'taux': 15, 'couleur': Colors.blue},
      {'mois': 'Fev', 'taux': 22, 'couleur': Colors.green},
      {'mois': 'Mar', 'taux': 18, 'couleur': Colors.orange},
      {'mois': 'Avr', 'taux': 35, 'couleur': Colors.red},
      {'mois': 'Mai', 'taux': 28, 'couleur': Colors.purple},
      {'mois': 'Juin', 'taux': 42, 'couleur': Colors.teal},
      {'mois': 'Juil', 'taux': 30, 'couleur': Colors.indigo},
      {'mois': 'Aout', 'taux': 25, 'couleur': Colors.cyan},
      {'mois': 'Sep', 'taux': 38, 'couleur': Colors.pink},
      {'mois': 'Oct', 'taux': 45, 'couleur': Colors.amber},
      {'mois': 'Nov', 'taux': 50, 'couleur': Colors.deepOrange},
      {'mois': 'Dec', 'taux': 55, 'couleur': Colors.brown},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sous-titre
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '📈 Performance des Comptes',
            style: TextStyle(
              fontSize: isSmallScreen ? 13 : 15,
              fontWeight: FontWeight.w600,
              color: Colors.blue.shade700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        // Graphique de performance
        SizedBox(
          height: isSmallScreen ? 200 : 250,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: performanceData.map((data) {
              final hauteur = (data['taux'] as int) / 60 * (isSmallScreen ? 160 : 200);
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${data['taux']}%',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 8 : 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: hauteur > 5 ? hauteur : 5,
                      width: isSmallScreen ? 16 : 24,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [data['couleur'] as Color, (data['couleur'] as Color).withOpacity(0.5)],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(isSmallScreen ? 4 : 6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data['mois'] as String,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 8 : 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        
        // Légende
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: performanceData.take(6).map((data) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (data['couleur'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: (data['couleur'] as Color).withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: data['couleur'] as Color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    data['mois'] as String,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 9 : 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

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

  Widget _buildStatCards(bool isSmallScreen) {
    return GridView.count(
      crossAxisCount: isSmallScreen ? 2 : 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: isSmallScreen ? 1.3 : 1.6,
      children: [
        _buildStatCard('Depenses Totales', '458 750 Ar', const Color(0xFF0B6E4F), Icons.trending_up, '+12.5%', Colors.green, const Color(0xFFE8F5E9)),
        _buildStatCard('Utilisation Budget', '71%', const Color(0xFFFF8F00), Icons.pie_chart, '+8.2%', Colors.orange, const Color(0xFFFFF3E0)),
        _buildStatCard('Nombre Operations', '1 234', const Color(0xFF1565C0), Icons.receipt_long, '+5.7%', Colors.blue, const Color(0xFFE3F2FD)),
        _buildStatCard('Moyenne Retraits/Mois', '38 229 Ar', const Color(0xFF2E7D32), Icons.calculate, '+3.4%', Colors.green, const Color(0xFFE8F5E9)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon, String variation, Color variationColor, Color bgColor) {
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
        ],
      ),
    );
  }

  Widget _buildChartSection(bool isSmallScreen) {
    final maxMontant = _depensesData.fold(0, (max, d) => d['montant'] > max ? d['montant'] : max) as int;
    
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
              children: _depensesData.asMap().entries.map((entry) {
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
                        data['mois'],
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

  Widget _buildExpenseDetail(bool isSmallScreen) {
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
              rows: _depensesData.asMap().entries.map((entry) {
                final index = entry.key;
                final data = entry.value;
                final bool isMax = data['montant'] == _depensesData.fold(0, (max, d) => d['montant'] > max ? d['montant'] : max);
                
                return DataRow(
                  color: MaterialStateProperty.resolveWith(
                    (states) => index % 2 == 0 ? Colors.grey.shade50 : Colors.white,
                  ),
                  cells: [
                    DataCell(Text(data['mois'], style: TextStyle(fontWeight: isMax ? FontWeight.bold : FontWeight.normal, color: isMax ? AppColors.vertPrincipal : AppColors.textPrimary))),
                    DataCell(Text('2025')),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isMax ? AppColors.vertPrincipal.withOpacity(0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${NumberFormat('#,##0', 'fr_FR').format(data['montant'])} Ar',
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
                          data['compte'] ?? '',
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

  // FOOTER AVEC 3 MENUS UNIQUEMENT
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
        ],
      ),
    );
  }
}