import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/constants.dart';
import '../screens/home_screen.dart';
import 'comptes_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  int _currentStep = 0;
  String _selectedCompte = '6561';
  final TextEditingController _montantController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();

  final List<String> _comptes = [
    '6561 - Frais de soins médicaux',
    '6562 - Frais de transport',
    '6563 - Frais de restauration',
    '6564 - Frais de formation',
    '6565 - Frais d\'infrastructure',
  ];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  int _footerIndex = 2;

  final Map<String, Map<String, dynamic>> _comptesData = {
    '6561': {'credit_initial': 500000, 'credit_actuel': 325000, 'taux': 35.0},
    '6562': {'credit_initial': 650000, 'credit_actuel': 520000, 'taux': 20.0},
    '6563': {'credit_initial': 450000, 'credit_actuel': 450000, 'taux': 0.0},
    '6564': {'credit_initial': 380000, 'credit_actuel': 350000, 'taux': 8.0},
    '6565': {'credit_initial': 750000, 'credit_actuel': 560000, 'taux': 25.0},
  };

  // ✅ Fonctions de calcul
  double getMontantEngager() {
    return double.tryParse(_montantController.text) ?? 0;
  }

  double getMontantLiquider() {
    return getMontantEngager() * 0.75;
  }

  double getResteALiquider() {
    return getMontantEngager() - getMontantLiquider();
  }

  double getNouveauCreditActuel() {
    final compteData = _comptesData[_selectedCompte];
    if (compteData != null) {
      return (compteData['credit_actuel'] ?? 0) - getMontantLiquider();
    }
    return 0;
  }

  double getTauxEngagement() {
    final compteData = _comptesData[_selectedCompte];
    if (compteData != null && compteData['credit_initial'] != null && compteData['credit_initial'] > 0) {
      return (getMontantEngager() / compteData['credit_initial']) * 100;
    }
    return 0;
  }

  double getTauxExecution() {
    final compteData = _comptesData[_selectedCompte];
    if (compteData != null && compteData['credit_actuel'] != null && compteData['credit_actuel'] > 0) {
      return (getMontantLiquider() / compteData['credit_actuel']) * 100;
    }
    return 0;
  }

  double getTauxLiquidation() {
    final montantEngager = getMontantEngager();
    if (montantEngager > 0) {
      return (getMontantLiquider() / montantEngager) * 100;
    }
    return 0;
  }

  String _formatAmount(double amount) {
    return NumberFormat('#,##0', 'fr_FR').format(amount) + ' Ar';
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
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
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.menu, color: AppColors.vertPrincipal, size: 28),
                    onPressed: () {
                      _scaffoldKey.currentState?.openDrawer();
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Effectuer une transaction',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.vertPrincipal,
                          ),
                        ),
                        Text(
                          'Remplissez les informations ci-dessous',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 11 : 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.vertPrincipal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        const Icon(Icons.notifications_outlined, color: AppColors.vertPrincipal, size: 24),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSteps(isSmallScreen),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              child: Column(
                children: [
                  _buildStepContent(isSmallScreen),
                  const SizedBox(height: 16),
                  _buildButtons(isSmallScreen),
                ],
              ),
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
            // Ne rien faire (déjà sur Transactions)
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

  Widget _buildSteps(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      color: Colors.white,
      child: Row(
        children: [
          _buildStepCircle('1', 'Compte', isSmallScreen, _currentStep >= 0),
          Expanded(
            child: Container(
              height: 2,
              color: _currentStep >= 1 ? AppColors.vertPrincipal : AppColors.border,
            ),
          ),
          _buildStepCircle('2', 'Montant', isSmallScreen, _currentStep >= 1),
          Expanded(
            child: Container(
              height: 2,
              color: _currentStep >= 2 ? AppColors.vertPrincipal : AppColors.border,
            ),
          ),
          _buildStepCircle('3', 'Confirmation', isSmallScreen, _currentStep >= 2),
        ],
      ),
    );
  }

  Widget _buildStepCircle(String number, String label, bool isSmallScreen, bool isActive) {
    return Column(
      children: [
        Container(
          width: isSmallScreen ? 30 : 36,
          height: isSmallScreen ? 30 : 36,
          decoration: BoxDecoration(
            color: isActive ? AppColors.vertPrincipal : AppColors.border,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                color: isActive ? Colors.white : AppColors.textTertiary,
                fontSize: isSmallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 9 : 11,
            color: isActive ? AppColors.vertPrincipal : AppColors.textTertiary,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStepContent(bool isSmallScreen) {
    switch (_currentStep) {
      case 0:
        return _buildCompteStep(isSmallScreen);
      case 1:
        return _buildMontantStep(isSmallScreen);
      case 2:
        return _buildConfirmationStep(isSmallScreen);
      default:
        return const SizedBox();
    }
  }

  Widget _buildCompteStep(bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          const Text(
            'Sélectionnez un compte',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedCompte,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.vertPrincipal, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              filled: true,
              fillColor: Colors.white,
            ),
            items: _comptes.map((compte) {
              return DropdownMenuItem(
                value: compte.split(' - ')[0],
                child: Text(compte),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCompte = value!;
                _montantController.clear();
                _confirmationController.clear();
              });
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.vertPrincipal.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.vertPrincipal.withOpacity(0.2),
              ),
            ),
            child: Column(
              children: [
                _buildInfoRow('Crédit initial', _formatAmount(_comptesData[_selectedCompte]?['credit_initial'] ?? 0)),
                _buildInfoRow('Crédit actuel', _formatAmount(_comptesData[_selectedCompte]?['credit_actuel'] ?? 0)),
                _buildInfoRow('Taux de régulation', '${_comptesData[_selectedCompte]?['taux'] ?? 0}%'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMontantStep(bool isSmallScreen) {
    final montantEngager = getMontantEngager();
    final montantLiquider = getMontantLiquider();
    final resteALiquider = getResteALiquider();
    final nouveauCredit = getNouveauCreditActuel();
    final tauxEngagement = getTauxEngagement();
    final tauxExecution = getTauxExecution();
    final tauxLiquidation = getTauxLiquidation();

    return Container(
      padding: const EdgeInsets.all(16),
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
          const Text(
            'Montant de la transaction',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _montantController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 14),
            onChanged: (value) {
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Entrez le montant à engager',
              prefixIcon: Icon(Icons.attach_money, color: AppColors.vertPrincipal),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.vertPrincipal, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.vertPrincipal.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _buildRecapRow('Montant à engager', _formatAmount(montantEngager), Colors.blue),
                const Divider(height: 10),
                _buildRecapRow('Montant à liquider (75%)', _formatAmount(montantLiquider), Colors.green),
                const Divider(height: 10),
                _buildRecapRow('Reste à liquider', _formatAmount(resteALiquider), Colors.orange),
                const Divider(height: 10),
                _buildRecapRow('Nouveau crédit actuel', _formatAmount(nouveauCredit), Colors.red),
                const Divider(height: 10),
                _buildRecapRow('Taux d\'engagement', '${tauxEngagement.toStringAsFixed(1)}%', Colors.purple),
                const Divider(height: 10),
                _buildRecapRow('Taux d\'exécution', '${tauxExecution.toStringAsFixed(1)}%', Colors.teal),
                const Divider(height: 10),
                _buildRecapRow('Taux de liquidation', '${tauxLiquidation.toStringAsFixed(1)}%', Colors.indigo),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationStep(bool isSmallScreen) {
    final montantEngager = getMontantEngager();
    final montantLiquider = getMontantLiquider();
    final resteALiquider = getResteALiquider();
    final nouveauCredit = getNouveauCreditActuel();
    final tauxEngagement = getTauxEngagement();
    final tauxExecution = getTauxExecution();
    final tauxLiquidation = getTauxLiquidation();

    return Container(
      padding: const EdgeInsets.all(16),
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
          const Text(
            'Confirmation',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmationController,
            obscureText: true,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Entrez votre code de confirmation',
              prefixIcon: Icon(Icons.lock_outline, color: AppColors.vertPrincipal),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.vertPrincipal, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.vertPrincipal.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _buildRecapRow('Compte', _selectedCompte),
                _buildRecapRow('Montant à engager', _formatAmount(montantEngager), Colors.blue),
                _buildRecapRow('Montant à liquider', _formatAmount(montantLiquider), Colors.green),
                _buildRecapRow('Reste à liquider', _formatAmount(resteALiquider), Colors.orange),
                _buildRecapRow('Taux d\'engagement', '${tauxEngagement.toStringAsFixed(1)}%', Colors.purple),
                _buildRecapRow('Taux d\'exécution', '${tauxExecution.toStringAsFixed(1)}%', Colors.teal),
                _buildRecapRow('Taux de liquidation', '${tauxLiquidation.toStringAsFixed(1)}%', Colors.indigo),
                _buildRecapRow('Nouveau crédit', _formatAmount(nouveauCredit), Colors.red),
                _buildRecapRow('Date', DateFormat('dd/MM/yyyy').format(DateTime.now())),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          Text(value, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRecapRow(String label, String value, [Color? color]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(bool isSmallScreen) {
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(() => _currentStep--),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Précédent'),
            ),
          ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: () {
              if (_currentStep < 2) {
                setState(() => _currentStep++);
              } else {
                _showApprovalDialog();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.vertPrincipal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(_currentStep < 2 ? 'Suivant' : 'Confirmer'),
          ),
        ),
      ],
    );
  }

  void _showApprovalDialog() {
    final montantEngager = getMontantEngager();
    final montantLiquider = getMontantLiquider();
    final resteALiquider = getResteALiquider();
    final nouveauCredit = getNouveauCreditActuel();
    final tauxEngagement = getTauxEngagement();
    final tauxExecution = getTauxExecution();
    final tauxLiquidation = getTauxLiquidation();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.assignment_turned_in, color: AppColors.vertPrincipal, size: 28),
            const SizedBox(width: 12),
            const Text('Demande d\'approbation'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRecapRow('Compte', _selectedCompte),
            _buildRecapRow('Montant à engager', _formatAmount(montantEngager), Colors.blue),
            _buildRecapRow('Montant à liquider', _formatAmount(montantLiquider), Colors.green),
            _buildRecapRow('Reste à liquider', _formatAmount(resteALiquider), Colors.orange),
            _buildRecapRow('Taux d\'engagement', '${tauxEngagement.toStringAsFixed(1)}%', Colors.purple),
            _buildRecapRow('Taux d\'exécution', '${tauxExecution.toStringAsFixed(1)}%', Colors.teal),
            _buildRecapRow('Taux de liquidation', '${tauxLiquidation.toStringAsFixed(1)}%', Colors.indigo),
            _buildRecapRow('Nouveau crédit', _formatAmount(nouveauCredit), Colors.red),
            _buildRecapRow('Demandeur', 'Utilisateur'),
            _buildRecapRow('Date', DateFormat('dd/MM/yyyy').format(DateTime.now())),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Refuser'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Transaction approuvée avec succès !'),
                  backgroundColor: AppColors.vertPrincipal,
                  duration: Duration(seconds: 3),
                ),
              );
              setState(() {
                _currentStep = 0;
                _montantController.clear();
                _confirmationController.clear();
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.vertPrincipal,
              foregroundColor: Colors.white,
            ),
            child: const Text('Approuver'),
          ),
        ],
      ),
    );
  }
}