// lib/screens/performance_analyse_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/compte_provider.dart';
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

class _PerformanceAnalyseScreenState extends State<PerformanceAnalyseScreen> {
  // ============================================================
  // VARIABLES DE FILTRES
  // ============================================================
  String _selectedAnnee = '2025';
  String _selectedPeriode = 'Annuel';
  String _selectedMois = 'Tous les mois';
  bool _isLoading = false;
  int _footerIndex = 3;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  final List<String> _annees = ['2022', '2023', '2024', '2025'];
  final List<String> _periodes = ['Mensuel', 'Annuel'];
  final List<String> _mois = [
    'Tous les mois',
    'Janvier', 'Fevrier', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Aout', 'Septembre', 'Octobre', 'Novembre', 'Decembre'
  ];

  // ============================================================
  // DONNEES
  // ============================================================
  List<Map<String, dynamic>> _comptes = [];
  
  final List<Color> _couleurs = [
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.red,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
    Colors.cyan,
    Colors.amber,
  ];

  // ============================================================
  // CYCLE DE VIE
  // ============================================================
  @override
  void initState() {
    super.initState();
    _chargerDonnees();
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
      
      if (compteProvider.comptes != null && compteProvider.comptes!.isNotEmpty) {
        final comptesData = compteProvider.comptes!;
        
        _comptes = comptesData.map((compte) {
          final creditInitial = (compte['credit_initial'] ?? 0).toDouble();
          final creditActuel = (compte['credit_actuel'] ?? 0).toDouble();
          final consomme = (compte['credit_consomme'] ?? 0).toDouble();
          final montantConsomme = consomme > 0 ? consomme : (creditInitial - creditActuel);
          
          final montantsMensuels = List<double>.generate(12, (index) {
            if (montantConsomme > 0) {
              final facteur = 0.5 + (index / 12) * 0.5;
              return (montantConsomme / 12) * facteur;
            }
            return 0.0;
          });
          
          return {
            ...compte,
            'montants': montantsMensuels,
            'montant_total': montantConsomme,
          };
        }).toList();
      } else {
        _utiliserDonneesDemo();
      }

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
        'montant_total': 17500.0,
        'credit_initial': 500000,
        'credit_actuel': 325000,
        'credit_consomme': 175000
      },
      {
        'num_compte': '6562', 
        'nom_compte': 'Frais de transport', 
        'montants': <double>[800, 600, 1000, 700, 900, 1100, 500, 1200, 800, 600, 1000, 900],
        'montant_total': 13000.0,
        'credit_initial': 650000,
        'credit_actuel': 520000,
        'credit_consomme': 130000
      },
      {
        'num_compte': '6563', 
        'nom_compte': 'Frais de restauration', 
        'montants': <double>[400, 300, 500, 200, 600, 700, 300, 400, 500, 200, 600, 800],
        'montant_total': 0.0,
        'credit_initial': 450000,
        'credit_actuel': 450000,
        'credit_consomme': 0
      },
      {
        'num_compte': '6564', 
        'nom_compte': 'Frais de formation', 
        'montants': <double>[1500, 1200, 1800, 900, 2000, 1600, 1400, 1700, 1300, 1900, 1500, 1100],
        'montant_total': 3000.0,
        'credit_initial': 380000,
        'credit_actuel': 350000,
        'credit_consomme': 30000
      },
      {
        'num_compte': '6565', 
        'nom_compte': "Frais d'infrastructure", 
        'montants': <double>[600, 700, 500, 800, 400, 900, 600, 500, 700, 800, 600, 900],
        'montant_total': 19000.0,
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

  List<double> _getMontantsFiltres(Map<String, dynamic> compte) {
    List<double> montants = [];
    
    if (compte.containsKey('montants')) {
      final rawMontants = compte['montants'] as List<dynamic>;
      montants = rawMontants.map((e) => (e ?? 0).toDouble()).cast<double>().toList();
    } else {
      final total = _getMontantTotal(compte);
      montants = List<double>.generate(12, (index) {
        if (total > 0) {
          return (total / 12) * (0.5 + (index / 12) * 0.5);
        }
        return 0.0;
      });
    }

    if (_selectedPeriode == 'Annuel') {
      return [montants.fold(0.0, (sum, e) => sum + e)];
    } else {
      if (_selectedMois == 'Tous les mois') {
        return montants;
      } else {
        final index = _mois.indexOf(_selectedMois) - 1;
        if (index >= 0 && index < montants.length) {
          return [montants[index]];
        }
        return [0.0];
      }
    }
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
      return '${(montant / 1000000).toStringAsFixed(1)} Million Ar';
    } else if (montant >= 1000) {
      return '${montant.toStringAsFixed(0)} Ar';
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
          } else if (index == 3) {
            // Deja sur Performance
          }
        },
      ),
      body: Column(
        children: [
          // HEADER
          _buildHeader(context, user, isSmallScreen),
          
          // CONTENU PRINCIPAL
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.vertPrincipal,
                    ),
                  )
                : _comptes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.analytics, size: 64, color: AppColors.textSecondary),
                            const SizedBox(height: 16),
                            Text(
                              'Aucune donnee disponible',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _chargerDonnees,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.vertPrincipal,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Charger les donnees'),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFilters(isSmallScreen),
                            const SizedBox(height: 16),
                            _buildCompteLePlusActif(isSmallScreen),
                            const SizedBox(height: 16),
                            _buildGraphiquePrincipal(isSmallScreen),
                            const SizedBox(height: 16),
                            _buildAnalyseComparative(isSmallScreen),
                            const SizedBox(height: 16),
                            _buildDetailMontants(isSmallScreen),
                          ],
                        ),
                      ),
          ),
          
          // FOOTER
          _buildCustomFooter(context, isSmallScreen),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER AVEC MENU HAMBURGER (comme dans home_screen)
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
          // MENU HAMBURGER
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
          
          // TITRE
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
          
          // PROFIL UTILISATEUR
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
          
          // NOTIFICATIONS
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
              if (_selectedPeriode == 'Mensuel')
                _buildFilterDropdown('Mois', _selectedMois, _mois, (value) => setState(() => _selectedMois = value!), isSmallScreen),
              IconButton(
                onPressed: _chargerDonnees,
                icon: const Icon(Icons.refresh, color: AppColors.vertPrincipal),
                tooltip: 'Rafraichir',
              ),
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
  // COMPTE LE PLUS ACTIF
  // ============================================================
  Widget _buildCompteLePlusActif(bool isSmallScreen) {
    final comptesTries = _getComptesTries();
    final compteActif = comptesTries.isNotEmpty ? comptesTries[0] : null;
    final montantTotal = compteActif != null ? _getMontantTotal(compteActif) : 0.0;
    final totalGeneral = _comptes.fold(0.0, (sum, c) => sum + _getMontantTotal(c));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.vertPrincipal, AppColors.vertSecondaire],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.vertPrincipal.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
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
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.emoji_events, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Compte le plus actif',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Base sur le montant total retire',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (compteActif != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${compteActif['num_compte'] ?? compteActif['num']} - ${compteActif['nom_compte'] ?? compteActif['nom']}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.trending_up, color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Montant total : ${_formatMontant(montantTotal)}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      totalGeneral > 0 
                          ? '${((montantTotal / totalGeneral) * 100).toStringAsFixed(1)}%'
                          : '0%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.vertPrincipal,
                      ),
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
  // GRAPHIQUE PRINCIPAL
  // ============================================================
  Widget _buildGraphiquePrincipal(bool isSmallScreen) {
    final comptesTries = _getComptesTries();
    final maxMontant = comptesTries.isNotEmpty ? _getMontantTotal(comptesTries[0]) : 1.0;
    final maxEchelle = maxMontant > 1200000 ? maxMontant * 1.1 : 1200000.0;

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
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart, color: AppColors.vertPrincipal, size: 24),
              const SizedBox(width: 12),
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
          _buildEchelleGraphique(isSmallScreen, maxEchelle),
          const SizedBox(height: 8),
          SizedBox(
            height: isSmallScreen ? 250 : 350,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: comptesTries.asMap().entries.map((entry) {
                final index = entry.key;
                final compte = entry.value;
                final montant = _getMontantTotal(compte);
                final hauteur = maxEchelle > 0 ? (montant / maxEchelle) * (isSmallScreen ? 200 : 300) : 0.0;
                final color = _couleurs[index % _couleurs.length];
                final hauteurFinale = hauteur > 5 ? hauteur : 5.0;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _formatMontantCourt(montant),
                          style: TextStyle(
                            fontSize: isSmallScreen ? 8 : 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: hauteurFinale,
                        width: isSmallScreen ? 20 : 40,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color, color.withOpacity(0.6)],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(isSmallScreen ? 4 : 8),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: color.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        compte['num_compte']?.toString() ?? compte['num']?.toString() ?? 'N/A',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 8 : 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          (compte['nom_compte'] ?? compte['nom'] ?? '').length > 10 
                              ? '${(compte['nom_compte'] ?? compte['nom'] ?? '').substring(0, 10)}...' 
                              : (compte['nom_compte'] ?? compte['nom'] ?? ''),
                          style: TextStyle(
                            fontSize: isSmallScreen ? 6 : 8,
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
          const Divider(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: comptesTries.asMap().entries.map((entry) {
              final index = entry.key;
              final compte = entry.value;
              final color = _couleurs[index % _couleurs.length];

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      compte['num_compte']?.toString() ?? compte['num']?.toString() ?? 'N/A',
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
      ),
    );
  }

  Widget _buildEchelleGraphique(bool isSmallScreen, double maxMontant) {
    final etapes = 6;
    final valeurs = List.generate(etapes + 1, (index) {
      return (maxMontant / etapes) * index;
    });

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: isSmallScreen ? 30 : 50,
            child: Text(
              '0',
              style: TextStyle(
                fontSize: isSmallScreen ? 8 : 10,
                color: AppColors.textSecondary,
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
                    height: 1,
                    color: AppColors.border,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: valeurs.map((valeur) {
                    return Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: 6,
                            width: 1,
                            color: AppColors.border,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatMontantCourt(valeur),
                            style: TextStyle(
                              fontSize: isSmallScreen ? 6 : 8,
                              color: AppColors.textSecondary,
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

  // ============================================================
  // ANALYSE COMPARATIVE
  // ============================================================
  Widget _buildAnalyseComparative(bool isSmallScreen) {
    final comptesTries = _getComptesTries();
    final totalGeneral = _comptes.fold(0.0, (sum, c) => sum + _getMontantTotal(c));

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
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.compare_arrows, color: AppColors.vertPrincipal, size: 24),
              const SizedBox(width: 12),
              Text(
                'Analyse Comparative des Comptes',
                style: TextStyle(
                  fontSize: isSmallScreen ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
              rows: comptesTries.asMap().entries.map((entry) {
                final index = entry.key;
                final compte = entry.value;
                final total = _getMontantTotal(compte);
                final moyenne = _getMontantMoyen(compte);
                final part = totalGeneral > 0 ? (total / totalGeneral) * 100 : 0;
                final numCompte = compte['num_compte']?.toString() ?? compte['num']?.toString() ?? 'N/A';
                final nomCompte = compte['nom_compte']?.toString() ?? compte['nom']?.toString() ?? 'Sans nom';

                return DataRow(
                  color: MaterialStateProperty.resolveWith(
                    (states) => index % 2 == 0 ? Colors.grey.shade50 : Colors.white,
                  ),
                  cells: [
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: index == 0 ? AppColors.vertPrincipal.withOpacity(0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          numCompte,
                          style: TextStyle(
                            fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal,
                            color: index == 0 ? AppColors.vertPrincipal : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        nomCompte,
                        style: TextStyle(
                          fontWeight: index == 0 ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        _formatMontant(total),
                        style: TextStyle(
                          fontWeight: index == 0 ? FontWeight.bold : FontWeight.normal,
                          color: index == 0 ? AppColors.vertPrincipal : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        _formatMontant(moyenne),
                      ),
                    ),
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
      ),
    );
  }

  // ============================================================
  // DETAIL DES MONTANTS
  // ============================================================
  Widget _buildDetailMontants(bool isSmallScreen) {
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
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.list_alt, color: AppColors.vertPrincipal, size: 24),
              const SizedBox(width: 12),
              Text(
                'Detail des montants par compte',
                style: TextStyle(
                  fontSize: isSmallScreen ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._comptes.map((compte) {
            final montantsFiltres = _getMontantsFiltres(compte);
            final total = _getMontantTotal(compte);
            final numCompte = compte['num_compte']?.toString() ?? compte['num']?.toString() ?? 'N/A';
            final nomCompte = compte['nom_compte']?.toString() ?? compte['nom']?.toString() ?? 'Sans nom';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white,
                    AppColors.vertPrincipal.withOpacity(0.03),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.vertPrincipal.withOpacity(0.08),
                    spreadRadius: 2,
                    blurRadius: 8,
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
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.vertPrincipal.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              numCompte,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.vertPrincipal,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            nomCompte,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.vertPrincipal.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Total: ${_formatMontant(total)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.vertPrincipal,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: montantsFiltres.asMap().entries.map((entry) {
                      final index = entry.key;
                      final montant = entry.value;
                      final seuil = 1000.0;
                      
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: montant > seuil ? AppColors.vertPrincipal.withOpacity(0.1) : Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: montant > seuil ? AppColors.vertPrincipal.withOpacity(0.3) : Colors.grey.shade300,
                          ),
                        ),
                        child: Text(
                          _selectedPeriode == 'Annuel' 
                              ? _formatMontant(montant)
                              : '${_mois[index + 1]}: ${_formatMontant(montant)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: montant > seuil ? AppColors.vertPrincipal : AppColors.textSecondary,
                            fontWeight: montant > seuil ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // ============================================================
  // FOOTER AVEC BOTTOM NAVIGATION BAR (comme dans home_screen)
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
          } else if (index == 3) {
            // Deja sur Performance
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