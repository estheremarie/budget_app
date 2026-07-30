// lib/screens/transactions_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../utils/constants.dart';
import '../providers/compte_provider.dart';
import '../providers/transaction_provider.dart';
import '../screens/home_screen.dart';
import 'comptes_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  int _currentStep = 0;
  String _selectedCompte = '';
  final TextEditingController _montantEngagerController = TextEditingController();
  final TextEditingController _montantLiquiderController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  int _footerIndex = 2;

  Map<String, Map<String, dynamic>> _comptesData = {};
  List<String> _compteList = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadComptes();
    });
  }

  Future<void> _loadComptes() async {
    final provider = context.read<CompteProvider>();
    await provider.loadComptes(annee: '2026');
    
    final comptes = provider.comptes;
    setState(() {
      _compteList = comptes.map((compte) {
        final numCompte = compte['num_compte']?.toString() ?? 'N/A';
        final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
        return '$numCompte - $nomCompte';
      }).toList();

      _comptesData = {};
      for (var compte in comptes) {
        final numCompte = compte['num_compte']?.toString() ?? '';
        _comptesData[numCompte] = {
          'id': compte['id'],
          'credit_initial': _toDouble(compte['credit_initial']),
          'credit_actuel': _toDouble(compte['credit_actuel']),
          'taux': _toDouble(compte['taux_global'] ?? compte['taux']),
          'nom_compte': compte['nom_compte']?.toString() ?? 'Sans nom',
          'region': compte['region']?.toString() ?? '',
          'annee': compte['annee']?.toString() ?? '2026',
        };
      }

      if (_compteList.isNotEmpty) {
        _selectedCompte = _compteList.first.split(' - ')[0];
      }
    });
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
      final cleaned = value.replaceAll(',', '.').trim();
      if (cleaned.isEmpty) return 0;
      return double.tryParse(cleaned)?.toInt() ?? 0;
    }
    return 0;
  }

  double getMontantEngager() {
    return double.tryParse(_montantEngagerController.text) ?? 0;
  }

  double getMontantLiquider() {
    return double.tryParse(_montantLiquiderController.text) ?? 0;
  }

  double getResteALiquider() {
    return getMontantEngager() - getMontantLiquider();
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
    final formatter = NumberFormat('#,##0', 'fr_FR');
    return formatter.format(amount) + ' Ar';
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  String _getFormattedDateForAPI() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _saveTransaction() async {
    final transactionProvider = context.read<TransactionProvider>();
    final compteData = _comptesData[_selectedCompte];
    final compteId = _toInt(compteData?['id']);

    final success = await transactionProvider.createTransaction({
      'compte_id': compteId,
      'num_compte': _selectedCompte,
      'nom_compte': compteData?['nom_compte'] ?? '',
      'montant_engager': getMontantEngager(),
      'montant_liquider': getMontantLiquider(),
      'date_transaction': _getFormattedDateForAPI(),
      'statut': 'approuve',
      'admin_id': 'admin',
      'taux_engagement': getTauxEngagement(),
      'taux_execution': getTauxExecution(),
      'taux_liquidation': getTauxLiquidation(),
    });

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Transaction enregistrée avec succès !'),
          backgroundColor: AppColors.orPrincipal,
          duration: Duration(seconds: 3),
        ),
      );
      setState(() {
        _currentStep = 0;
        _montantEngagerController.clear();
        _montantLiquiderController.clear();
        _confirmationController.clear();
      });
    } else if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ ${transactionProvider.errorMessage ?? 'Erreur lors de l\'enregistrement'}'),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.bluePrincipal,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: AppColors.orPrincipal, size: 28),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Effectuer une transaction',
              style: TextStyle(
                fontSize: isSmallScreen ? 20 : 22,
                fontWeight: FontWeight.bold,
                color: AppColors.orClair,
              ),
            ),
            Text(
              'Remplissez les informations ci-dessous',
              style: TextStyle(
                fontSize: isSmallScreen ? 14 : 16,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          // ✅ ICÔNE NOTIFICATIONS SANS BADGE ROUGE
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
            // Ne rien faire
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
        children: [
          _buildStepCircle('1', 'Compte', isSmallScreen, _currentStep >= 0),
          Expanded(
            child: Container(
              height: 2,
              color: _currentStep >= 1 ? AppColors.orPrincipal : Colors.white24,
            ),
          ),
          _buildStepCircle('2', 'Montant', isSmallScreen, _currentStep >= 1),
          Expanded(
            child: Container(
              height: 2,
              color: _currentStep >= 2 ? AppColors.orPrincipal : Colors.white24,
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
          width: isSmallScreen ? 34 : 40,
          height: isSmallScreen ? 34 : 40,
          decoration: BoxDecoration(
            gradient: isActive ? AppColors.gradientOr : null,
            color: isActive ? null : Colors.white24,
            shape: BoxShape.circle,
            boxShadow: isActive ? [AppColors.shadowOr] : null,
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                color: isActive ? AppColors.bluePrincipal : Colors.white54,
                fontSize: isSmallScreen ? 15 : 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 12 : 14,
            color: isActive ? AppColors.orClair : Colors.white54,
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

  // ============================================================
  // ÉTAPE 1 : SÉLECTION DU COMPTE
  // ============================================================
  Widget _buildCompteStep(bool isSmallScreen) {
    final compteActif = _selectedCompte.isNotEmpty ? _selectedCompte : null;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppColors.orPrincipal.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.orPrincipal.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [AppColors.shadowOr],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance, color: AppColors.orPrincipal, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Sélectionnez un compte',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.bluePrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: compteActif,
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
                borderSide: BorderSide(color: AppColors.orPrincipal, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              filled: true,
              fillColor: Colors.white,
            ),
            items: _compteList.map((compte) {
              final numCompte = compte.split(' - ')[0];
              return DropdownMenuItem(
                value: numCompte,
                child: Text(
                  compte,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.bluePrincipal,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCompte = value!;
                _montantEngagerController.clear();
                _montantLiquiderController.clear();
                _confirmationController.clear();
              });
            },
            hint: const Text('Choisir un compte', style: TextStyle(fontSize: 15)),
          ),
          if (_selectedCompte.isNotEmpty && _comptesData.containsKey(_selectedCompte))
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: AppColors.gradientOr,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_selectedCompte} - ${_comptesData[_selectedCompte]?['nom_compte'] ?? ''}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.trending_down, color: Colors.white70, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Taux de liquidation: ${_comptesData[_selectedCompte]?['taux'] ?? 0}%',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.money_off, color: Colors.white70, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Reste à liquider: ${_formatAmount(_toDouble(_comptesData[_selectedCompte]?['credit_actuel']))}',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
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
  // ÉTAPE 2 : MONTANTS
  // ============================================================
  Widget _buildMontantStep(bool isSmallScreen) {
    final montantEngager = getMontantEngager();
    final montantLiquider = getMontantLiquider();
    final resteALiquider = getResteALiquider();
    final tauxEngagement = getTauxEngagement();
    final tauxExecution = getTauxExecution();
    final tauxLiquidation = getTauxLiquidation();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppColors.orPrincipal.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.orPrincipal.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [AppColors.shadowOr],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.attach_money, color: AppColors.orPrincipal, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Montants de la transaction',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.bluePrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          TextField(
            controller: _montantEngagerController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 16, color: AppColors.bluePrincipal),
            onChanged: (value) {
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Entrez le montant à engager',
              hintStyle: TextStyle(fontSize: 15, color: Colors.grey.shade400),
              prefixIcon: Icon(Icons.trending_up, color: AppColors.orPrincipal, size: 24),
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
                borderSide: BorderSide(color: AppColors.orPrincipal, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              filled: true,
              fillColor: Colors.white,
              suffixText: 'Ar',
              suffixStyle: TextStyle(
                color: AppColors.orPrincipal,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          TextField(
            controller: _montantLiquiderController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 16, color: AppColors.bluePrincipal),
            onChanged: (value) {
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Entrez le montant à liquider',
              hintStyle: TextStyle(fontSize: 15, color: Colors.grey.shade400),
              prefixIcon: Icon(Icons.trending_down, color: AppColors.success, size: 24),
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
                borderSide: BorderSide(color: AppColors.orPrincipal, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              filled: true,
              fillColor: Colors.white,
              suffixText: 'Ar',
              suffixStyle: TextStyle(
                color: AppColors.orPrincipal,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.bluePrincipal.withOpacity(0.05),
                  AppColors.orPrincipal.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.orPrincipal.withOpacity(0.15),
              ),
            ),
            child: Column(
              children: [
                _buildRecapRow('Montant à engager', _formatAmount(montantEngager), AppColors.orPrincipal),
                const Divider(height: 8),
                _buildRecapRow('Montant à liquider', _formatAmount(montantLiquider), AppColors.success),
                const Divider(height: 8),
                _buildRecapRow('Reste à liquider', _formatAmount(resteALiquider), AppColors.warning),
                const Divider(height: 8),
                _buildRecapRow("Taux d'engagement", '${tauxEngagement.toStringAsFixed(1)}%', AppColors.bluePrincipal),
                const Divider(height: 8),
                _buildRecapRow("Taux d'exécution", '${tauxExecution.toStringAsFixed(1)}%', AppColors.success),
                const Divider(height: 8),
                _buildRecapRow('Taux de liquidation', '${tauxLiquidation.toStringAsFixed(1)}%', AppColors.orPrincipal),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ÉTAPE 3 : CONFIRMATION
  // ============================================================
  Widget _buildConfirmationStep(bool isSmallScreen) {
    final montantEngager = getMontantEngager();
    final montantLiquider = getMontantLiquider();
    final resteALiquider = getResteALiquider();
    final tauxEngagement = getTauxEngagement();
    final tauxExecution = getTauxExecution();
    final tauxLiquidation = getTauxLiquidation();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppColors.orPrincipal.withOpacity(0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.orPrincipal.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [AppColors.shadowOr],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified, color: AppColors.orPrincipal, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Confirmation',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.bluePrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          TextField(
            controller: _confirmationController,
            obscureText: true,
            style: const TextStyle(fontSize: 16, color: AppColors.bluePrincipal),
            decoration: InputDecoration(
              hintText: 'Entrez votre code de confirmation',
              hintStyle: TextStyle(fontSize: 15, color: Colors.grey.shade400),
              prefixIcon: Icon(Icons.lock_outline, color: AppColors.orPrincipal, size: 24),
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
                borderSide: BorderSide(color: AppColors.orPrincipal, width: 2),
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
              gradient: LinearGradient(
                colors: [
                  AppColors.bluePrincipal.withOpacity(0.05),
                  AppColors.orPrincipal.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.orPrincipal.withOpacity(0.15),
              ),
            ),
            child: Column(
              children: [
                _buildRecapRow('Compte', _selectedCompte.isNotEmpty ? '$_selectedCompte - ${_comptesData[_selectedCompte]?['nom_compte'] ?? ''}' : 'Non sélectionné'),
                const Divider(height: 8),
                _buildRecapRow('Montant à engager', _formatAmount(montantEngager), AppColors.orPrincipal),
                const Divider(height: 8),
                _buildRecapRow('Montant à liquider', _formatAmount(montantLiquider), AppColors.success),
                const Divider(height: 8),
                _buildRecapRow('Reste à liquider', _formatAmount(resteALiquider), AppColors.warning),
                const Divider(height: 8),
                _buildRecapRow("Taux d'engagement", '${tauxEngagement.toStringAsFixed(1)}%', AppColors.bluePrincipal),
                const Divider(height: 8),
                _buildRecapRow("Taux d'exécution", '${tauxExecution.toStringAsFixed(1)}%', AppColors.success),
                const Divider(height: 8),
                _buildRecapRow('Taux de liquidation', '${tauxLiquidation.toStringAsFixed(1)}%', AppColors.orPrincipal),
                const Divider(height: 8),
                _buildRecapRow('Date', _getFormattedDate()),
              ],
            ),
          ),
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
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: color ?? AppColors.bluePrincipal,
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
                side: BorderSide(color: AppColors.orPrincipal),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Précédent', style: TextStyle(color: AppColors.orPrincipal, fontSize: 16)),
            ),
          ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: () {
              if (_selectedCompte.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Veuillez sélectionner un compte'),
                    backgroundColor: AppColors.warning,
                  ),
                );
                return;
              }
              if (_currentStep < 2) {
                if (_currentStep == 1) {
                  final montantEngager = getMontantEngager();
                  final montantLiquider = getMontantLiquider();
                  if (montantEngager <= 0 || montantLiquider <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Veuillez entrer des montants valides'),
                        backgroundColor: AppColors.warning,
                      ),
                    );
                    return;
                  }
                  if (montantLiquider > montantEngager) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Le montant à liquider ne peut pas dépasser le montant à engager'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                    return;
                  }
                }
                setState(() => _currentStep++);
              } else {
                _showApprovalDialog();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orPrincipal,
              foregroundColor: AppColors.bluePrincipal,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              _currentStep < 2 ? 'Suivant' : 'Confirmer',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  void _showApprovalDialog() {
    final montantEngager = getMontantEngager();
    final montantLiquider = getMontantLiquider();
    final resteALiquider = getResteALiquider();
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
            Icon(Icons.assignment_turned_in, color: AppColors.orPrincipal, size: 28),
            const SizedBox(width: 12),
            Text(
              'Demande d\'approbation',
              style: TextStyle(color: AppColors.bluePrincipal, fontSize: 18),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRecapRow('Compte', _selectedCompte.isNotEmpty ? '$_selectedCompte - ${_comptesData[_selectedCompte]?['nom_compte'] ?? ''}' : 'Non sélectionné'),
              _buildRecapRow('Montant à engager', _formatAmount(montantEngager), AppColors.orPrincipal),
              _buildRecapRow('Montant à liquider', _formatAmount(montantLiquider), AppColors.success),
              _buildRecapRow('Reste à liquider', _formatAmount(resteALiquider), AppColors.warning),
              _buildRecapRow("Taux d'engagement", '${tauxEngagement.toStringAsFixed(1)}%', AppColors.bluePrincipal),
              _buildRecapRow("Taux d'exécution", '${tauxExecution.toStringAsFixed(1)}%', AppColors.success),
              _buildRecapRow('Taux de liquidation', '${tauxLiquidation.toStringAsFixed(1)}%', AppColors.orPrincipal),
              _buildRecapRow('Demandeur', 'Utilisateur'),
              _buildRecapRow('Date', _getFormattedDate()),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Refuser', style: TextStyle(fontSize: 15)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _saveTransaction();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orPrincipal,
              foregroundColor: AppColors.bluePrincipal,
            ),
            child: const Text('Approuver', style: TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
  }
}