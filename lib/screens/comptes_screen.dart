// lib/screens/comptes_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/compte_provider.dart';
import '../utils/constants.dart';
import 'transactions_screen.dart' as transactions;
import 'home_screen.dart';

class ComptesScreen extends StatefulWidget {
  const ComptesScreen({super.key});

  @override
  State<ComptesScreen> createState() => _ComptesScreenState();
}

class _ComptesScreenState extends State<ComptesScreen>
    with SingleTickerProviderStateMixin {
  String _selectedAnnee = '2026';
  final List<String> _annees = ['2026'];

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
    final provider = context.read<CompteProvider>();
    await provider.loadComptes(annee: _selectedAnnee);
    await provider.loadStats();
    if (mounted) {
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CompteProvider>();
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.bluePrincipal,
        elevation: 0,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: Icon(Icons.menu, color: AppColors.orPrincipal, size: 28),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
              tooltip: 'Ouvrir le menu',
            );
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Liste des comptes budgetaires',
              style: TextStyle(
                fontSize: isSmallScreen ? 20 : 22,
                fontWeight: FontWeight.bold,
                color: AppColors.orClair,
              ),
            ),
            Text(
              'Gestion et suivi des comptes',
              style: TextStyle(
                fontSize: isSmallScreen ? 14 : 16,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.orPrincipal.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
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
      body: Column(
        children: [
          _buildFilters(isSmallScreen),
          Expanded(
            child: provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.orPrincipal,
                    ),
                  )
                : provider.comptes.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.account_balance,
                                size: 64, color: AppColors.textSecondary),
                            SizedBox(height: 16),
                            Text(
                              'Aucun compte trouve',
                              style: TextStyle(
                                fontSize: 18,
                                color: AppColors.textSecondary,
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

  Widget _buildCustomFooter(bool isSmallScreen) {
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
            // Ne rien faire (deja sur Comptes)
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
        ],
      ),
    );
  }

  Widget _buildFilters(bool isSmallScreen) {
    final provider = context.watch<CompteProvider>();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 12 : 20,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.blueFonce,
        border: Border(
          bottom: BorderSide(
            color: AppColors.orPrincipal.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Comptes budgetaires',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 22,
              fontWeight: FontWeight.bold,
              color: AppColors.orClair,
            ),
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.orPrincipal.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.bluePrincipal,
                ),
                child: DropdownButton<String>(
                  value: _selectedAnnee,
                  icon: Icon(Icons.arrow_drop_down,
                      color: AppColors.orPrincipal, size: 18),
                  underline: const SizedBox(),
                  isDense: true,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    color: AppColors.orClair,
                    fontWeight: FontWeight.w500,
                  ),
                  items: _annees.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedAnnee = value!;
                    });
                    _loadData();
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: provider.isLoading ? null : _showInitialiserDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orPrincipal,
                  foregroundColor: AppColors.bluePrincipal,
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 8 : 16,
                    vertical: isSmallScreen ? 6 : 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 2,
                  shadowColor: AppColors.orPrincipal.withOpacity(0.3),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: isSmallScreen ? 18 : 20),
                    const SizedBox(width: 4),
                    Text(
                      isSmallScreen ? 'Init' : 'Initialiser',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 13 : 16,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildDesktopTable(List<Map<String, dynamic>> comptes) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppColors.orPrincipal.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.orPrincipal.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.bluePrincipal.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 12,
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 16,
          headingRowColor: MaterialStateProperty.resolveWith(
            (states) => AppColors.orPrincipal.withOpacity(0.12),
          ),
          headingTextStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.bluePrincipal,
            fontSize: 15,
          ),
          dataRowColor: MaterialStateProperty.resolveWith(
            (states) => Colors.white,
          ),
          columns: const [
            DataColumn(label: Text('N°',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text('COMPTE',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text('CREDIT INITIAL',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text('CREDIT ACTUEL',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text('TAUX',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            DataColumn(label: Text('ACTIONS',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
          ],
          rows: comptes.asMap().entries.map((entry) {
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

            return DataRow(
              color: MaterialStateProperty.resolveWith(
                (states) => index % 2 == 0
                    ? AppColors.orPrincipal.withOpacity(0.04)
                    : Colors.white,
              ),
              cells: [
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientOr,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      numCompte,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.bluePrincipal,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                DataCell(Text(
                  nomCompte,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppColors.bluePrincipal,
                    fontSize: 14,
                  ),
                )),
                DataCell(Text(
                  _formatAmount(creditInitial),
                  style: const TextStyle(
                    color: AppColors.orPrincipal,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                )),
                DataCell(Text(
                  _formatAmount(creditActuel),
                  style: const TextStyle(
                    color: AppColors.bluePrincipal,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                )),
                DataCell(_buildTauxChip(taux)),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildActionButton(
                        Icons.trending_up,
                        Colors.blue,
                        () => _showTrimestreDialog(compte),
                        tooltip: 'Voir les détails trimestriels',
                      ),
                      const SizedBox(width: 4),
                      _buildActionButton(
                        Icons.edit,
                        AppColors.orPrincipal,
                        () => _showModifierDialog(compte),
                        tooltip: 'Modifier le compte',
                      ),
                      const SizedBox(width: 4),
                      _buildActionButton(
                        Icons.delete_outline,
                        AppColors.error,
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

  Widget _buildMobileList(List<Map<String, dynamic>> comptes) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: comptes.length,
      itemBuilder: (context, index) {
        final compte = comptes[index];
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
        final double consomme = creditInitial - creditActuel;
        final double pourcentageConsomme = creditInitial > 0
            ? (consomme / creditInitial) * 100
            : 0;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                AppColors.orPrincipal.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.orPrincipal.withOpacity(0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.bluePrincipal.withOpacity(0.08),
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientOr,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'N° $numCompte',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.bluePrincipal,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  _buildTauxChip(taux),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                nomCompte,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 17,
                  color: AppColors.bluePrincipal,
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
                          'Credit initial',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          _formatAmount(creditInitial),
                          style: const TextStyle(
                            color: AppColors.orPrincipal,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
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
                          'Credit actuel',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          _formatAmount(creditActuel),
                          style: const TextStyle(
                            color: AppColors.bluePrincipal,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pourcentageConsomme / 100,
                  backgroundColor: Colors.grey.shade200,
                  color: pourcentageConsomme > 80
                      ? AppColors.error
                      : pourcentageConsomme > 50
                          ? Colors.orange
                          : AppColors.orPrincipal,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Consommé: ${_formatAmount(consomme)}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    '${pourcentageConsomme.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: pourcentageConsomme > 80
                          ? AppColors.error
                          : pourcentageConsomme > 50
                              ? Colors.orange
                              : AppColors.orPrincipal,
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
                    Colors.blue,
                    () => _showTrimestreDialog(compte),
                    tooltip: 'Détails trimestriels',
                    small: true,
                  ),
                  const SizedBox(width: 4),
                  _buildActionButton(
                    Icons.edit,
                    AppColors.orPrincipal,
                    () => _showModifierDialog(compte),
                    tooltip: 'Modifier',
                    small: true,
                  ),
                  const SizedBox(width: 4),
                  _buildActionButton(
                    Icons.delete_outline,
                    AppColors.error,
                    () => _showDeleteDialog(id, compte),
                    tooltip: 'Supprimer',
                    small: true,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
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

  Widget _buildTauxChip(double taux) {
    Color color;
    if (taux > 30) {
      color = AppColors.error;
    } else if (taux > 20) {
      color = Colors.orange;
    } else if (taux > 10) {
      color = AppColors.orPrincipal;
    } else if (taux > 0) {
      color = AppColors.bluePrincipal;
    } else {
      color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.percent, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '${taux.toStringAsFixed(1)}%',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, Color color, VoidCallback onPressed,
      {bool small = false, String? tooltip}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: tooltip ?? '',
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Icon(
              icon,
              size: small ? 18 : 22,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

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
                        gradient: AppColors.gradientOr,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.account_balance_wallet,
                          color: AppColors.bluePrincipal, size: 28),
                    ),
                    const SizedBox(width: 16),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Initialiser un compte',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.bluePrincipal),
                        ),
                        Text(
                          'Remplissez les informations',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 24, color: AppColors.orPrincipal),
                _buildFormField(_numController, 'Numero de compte', Icons.numbers,
                    hint: 'ex: 6561'),
                const SizedBox(height: 16),
                _buildFormField(_nomController, 'Nom du compte',
                    Icons.account_balance,
                    hint: 'ex: Frais de transport'),
                const SizedBox(height: 16),
                _buildFormField(
                    _creditInitialController, 'Credit initial (Ar)',
                    Icons.attach_money,
                    hint: 'ex: 500000', isCurrency: true),
                const SizedBox(height: 16),
                _buildFormField(
                    _creditActuelController, 'Credit actuel (Ar)',
                    Icons.money_off,
                    hint: 'ex: 325000', isCurrency: true),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.bluePrincipal.withOpacity(0.05),
                        AppColors.orPrincipal.withOpacity(0.05)
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.orPrincipal.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: AppColors.orPrincipal, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '💡 Les taux de regulation seront calcules automatiquement.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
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
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Annuler',
                          style: TextStyle(color: Colors.grey, fontSize: 14)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _submitNewCompte,
                      icon: const Icon(Icons.save, size: 18),
                      label: const Text('Initialiser'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orPrincipal,
                        foregroundColor: AppColors.bluePrincipal,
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
                      gradient: AppColors.gradientOr,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.edit,
                        color: AppColors.bluePrincipal, size: 28),
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Modifier le compte',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.bluePrincipal),
                      ),
                      Text(
                        'Mettez a jour les informations',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 24, color: AppColors.orPrincipal),
              _buildFormField(_editNumController, 'Numero de compte',
                  Icons.numbers,
                  hint: '', enabled: false),
              const SizedBox(height: 16),
              _buildFormField(_editNomController, 'Nom du compte',
                  Icons.account_balance,
                  hint: ''),
              const SizedBox(height: 16),
              _buildFormField(
                  _editCreditInitialController, 'Credit initial (Ar)',
                  Icons.attach_money,
                  hint: '', isCurrency: true),
              const SizedBox(height: 16),
              _buildFormField(
                  _editCreditActuelController, 'Credit actuel (Ar)',
                  Icons.money_off,
                  hint: '', isCurrency: true),
              const SizedBox(height: 16),
              _buildFormField(_editTauxController, 'Taux de regulation (%)',
                  Icons.percent,
                  hint: '', enabled: false),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler',
                        style: TextStyle(color: Colors.grey, fontSize: 14)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => _submitUpdateCompte(id),
                    icon: const Icon(Icons.save, size: 18),
                    label: const Text('Modifier'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orPrincipal,
                      foregroundColor: AppColors.bluePrincipal,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber, color: AppColors.error, size: 28),
            const SizedBox(width: 8),
            const Text('Supprimer le compte',
                style: TextStyle(color: AppColors.bluePrincipal, fontSize: 18)),
          ],
        ),
        content: Text(
          'Voulez-vous vraiment supprimer le compte $numCompte - $nomCompte ?',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(fontSize: 14)),
          ),
          ElevatedButton(
            onPressed: () => _deleteCompte(id),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer', style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _showTrimestreDialog(Map<String, dynamic> compte) {
    final String numCompte = compte['num_compte']?.toString() ??
        compte['num']?.toString() ??
        '';
    final String nomCompte = compte['nom_compte']?.toString() ??
        compte['nom']?.toString() ??
        '';
    final double taux = _toDouble(compte['taux_global'] ?? compte['taux']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.trending_up,
                color: AppColors.orPrincipal, size: 28),
            const SizedBox(width: 8),
            const Text('Details du trimestre',
                style: TextStyle(color: AppColors.bluePrincipal, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Compte: $numCompte - $nomCompte',
                style: const TextStyle(color: AppColors.bluePrincipal, fontSize: 15)),
            const SizedBox(height: 8),
            const Text('Taux de regulation:',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            Text(
              '${taux.toStringAsFixed(1)}%',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.orPrincipal),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer', style: TextStyle(fontSize: 14)),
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
      style: const TextStyle(fontSize: 16, color: AppColors.bluePrincipal),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade400),
        labelStyle: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.orPrincipal, size: 24),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.orPrincipal, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        isDense: true,
        filled: true,
        fillColor: enabled ? Colors.white : Colors.grey.shade50,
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

  Future<void> _submitNewCompte() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CompteProvider>();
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Compte cree avec succes !'),
          backgroundColor: AppColors.orPrincipal,
          duration: Duration(seconds: 2),
        ),
      );
      await _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erreur lors de la creation'),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _submitUpdateCompte(int id) async {
    final provider = context.read<CompteProvider>();

    final success = await provider.updateCompte(id, {
      'nom_compte': _editNomController.text,
      'credit_initial': double.parse(_editCreditInitialController.text),
      'credit_actuel': double.parse(_editCreditActuelController.text),
    });

    Navigator.pop(context);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              '✅ Compte modifie avec succes ! Le taux de regulation trimestriel a ete mis a jour automatiquement.'),
          backgroundColor: AppColors.orPrincipal,
          duration: Duration(seconds: 3),
        ),
      );
      await _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erreur lors de la modification'),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _deleteCompte(int id) async {
    Navigator.pop(context);

    final provider = context.read<CompteProvider>();
    final success = await provider.deleteCompte(id);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Compte supprime avec succes !'),
          backgroundColor: AppColors.orPrincipal,
          duration: Duration(seconds: 2),
        ),
      );
      await _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erreur lors de la suppression'),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  String _formatAmount(double amount) {
    return NumberFormat('#,##0', 'fr_FR').format(amount) + ' Ar';
  }
}