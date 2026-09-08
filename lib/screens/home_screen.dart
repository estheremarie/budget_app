// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/compte_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/sidebar.dart';
import '../utils/responsive_utils.dart';
import 'comptes_screen.dart';
import 'transactions_screen.dart' as transactions;
import 'performance_analyse_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardContent(),
    const ComptesScreen(),
    transactions.TransactionsScreen(),
    const PerformanceAnalyseScreen(),
  ];

  void _onSidebarTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveUtils.isDesktop(context);

    if (isDesktop) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F9FC),
        body: Row(
          children: [
            Sidebar(
              selectedIndex: _selectedIndex,
              onItemTap: _onSidebarTap,
            ),
            Expanded(
              child: _screens[_selectedIndex],
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      drawer: Sidebar(
        selectedIndex: _selectedIndex,
        onItemTap: (index) {
          _onSidebarTap(index);
          Navigator.pop(context);
        },
      ),
      body: _screens[_selectedIndex],
    );
  }
}

// ============================================================
// DASHBOARD CONTENT
// ============================================================
class DashboardContent extends StatefulWidget {
  const DashboardContent({super.key});

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent>
    with SingleTickerProviderStateMixin {
  // ✅ COULEURS
  static const Color primaryText = Color(0xFF17324D);
  static const Color secondaryText = Color(0xFF6B7280);
  static const Color bgColor = Color(0xFFF7F9FC);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color cardBgAlt = Color(0xFFF7F9FC);
  static const Color cardBorder = Color(0xFFDDE5EC);
  static const Color blueColor = Color(0xFF1976D2);
  static const Color turquoiseColor = Color(0xFF12877D);
  static const Color orangeColor = Color(0xFFF2A900);
  static const Color purpleColor = Color(0xFF7C4DCC);
  static const Color greenColor = Color(0xFF159A6C);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color borderColor = Color(0xFFE2E8F0);
  static const Color headerBg = Color(0xFF12324A);

  int _notificationCount = 0;
  List<Map<String, dynamic>> _notificationsList = [];
  String _notificationFilter = 'toutes';

  String _selectedAnnee = '2026';
  String _selectedMois = 'Tous';
  final List<String> _annees = ['2026', '2025', '2024', '2023', '2022'];
  final List<String> _mois = [
    'Tous', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  double _creditInitialTotal = 0.0;
  double _creditActuelTotal = 0.0;
  double _totalEngage = 0.0;
  double _totalLiquide = 0.0;
  int _totalComptes = 0;
  double _tauxEngagement = 0.0;
  double _tauxLiquidation = 0.0;
  double _tauxExecution = 0.0;
  List<Map<String, dynamic>> _activitesRecentes = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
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
    super.dispose();
  }

  Future<void> _loadData() async {
    final dashboardProvider = context.read<DashboardProvider>();
    final authProvider = context.read<AuthProvider>();
    final compteProvider = context.read<CompteProvider>();
    final transactionProvider = context.read<TransactionProvider>();
    
    if (authProvider.token != null && authProvider.token!.isNotEmpty) {
      final token = authProvider.token!;
      dashboardProvider.setToken(token);
      compteProvider.setToken(token);
      transactionProvider.setToken(token);
    }
    
    await dashboardProvider.refreshAllWithBackend(annee: _selectedAnnee);
    await compteProvider.loadComptes(annee: _selectedAnnee);
    await transactionProvider.loadTransactions();

    final comptes = compteProvider.comptes;
    final engagements = transactionProvider.engagements;
    final liquidations = transactionProvider.liquidations;
    
    List<Map<String, dynamic>> filteredEngagements = engagements;
    List<Map<String, dynamic>> filteredLiquidations = liquidations;
    
    if (_selectedMois != 'Tous') {
      final moisMap = {
        'Janvier': 1, 'Février': 2, 'Mars': 3, 'Avril': 4, 'Mai': 5, 'Juin': 6,
        'Juillet': 7, 'Août': 8, 'Septembre': 9, 'Octobre': 10, 'Novembre': 11, 'Décembre': 12
      };
      final moisNumero = moisMap[_selectedMois];
      if (moisNumero != null) {
        filteredEngagements = engagements.where((eng) {
          final date = eng['date']?.toString() ?? '';
          try {
            final parts = date.split('/');
            if (parts.length >= 2) {
              final mois = int.tryParse(parts[1]);
              return mois == moisNumero;
            }
          } catch (e) {}
          return false;
        }).toList();
        
        filteredLiquidations = liquidations.where((liq) {
          final date = liq['date']?.toString() ?? '';
          try {
            final parts = date.split('/');
            if (parts.length >= 2) {
              final mois = int.tryParse(parts[1]);
              return mois == moisNumero;
            }
          } catch (e) {}
          return false;
        }).toList();
      }
    }
    
    _totalComptes = comptes.length;
    _creditInitialTotal = 0.0;
    _creditActuelTotal = 0.0;
    
    for (var compte in comptes) {
      _creditInitialTotal += _toDouble(compte['credit_initial']);
      _creditActuelTotal += _toDouble(compte['credit_actuel']);
    }
    
    _totalEngage = 0.0;
    for (var eng in filteredEngagements) {
      _totalEngage += _toDouble(eng['montant']);
    }
    
    _totalLiquide = 0.0;
    for (var liq in filteredLiquidations) {
      _totalLiquide += _toDouble(liq['montant']);
    }
    
    _tauxEngagement = _creditInitialTotal > 0 ? (_totalEngage / _creditInitialTotal) * 100 : 0.0;
    _tauxLiquidation = _totalEngage > 0 ? (_totalLiquide / _totalEngage) * 100 : 0.0;
    _tauxExecution = _totalEngage > 0 ? (_totalLiquide / _totalEngage) * 100 : 0.0;
    
    _activitesRecentes = [];
    
    for (var eng in filteredEngagements) {
      _activitesRecentes.add({
        'id': eng['id'] ?? 'ENG-${DateTime.now().millisecondsSinceEpoch}',
        'type': 'engagement',
        'date': eng['date'] ?? '',
        'num_compte': eng['compte'] ?? 'N/A',
        'nom_compte': eng['nom_compte'] ?? 'Sans nom',
        'montant': _toDouble(eng['montant']),
        'statut': eng['statut'] ?? 'en_attente',
        'annee': eng['annee'] ?? '2026',
      });
    }
    
    for (var liq in filteredLiquidations) {
      _activitesRecentes.add({
        'id': liq['id'] ?? 'LIQ-${DateTime.now().millisecondsSinceEpoch}',
        'type': 'liquidation',
        'date': liq['date'] ?? '',
        'num_compte': liq['compte'] ?? 'N/A',
        'nom_compte': liq['nom_compte'] ?? 'Sans nom',
        'montant': _toDouble(liq['montant']),
        'statut': liq['statut'] ?? 'en_attente',
        'annee': liq['annee'] ?? '2026',
      });
    }
    
    _activitesRecentes.sort((a, b) {
      final dateA = a['date'] ?? '';
      final dateB = b['date'] ?? '';
      return dateB.compareTo(dateA);
    });
    
    if (_activitesRecentes.length > 5) {
      _activitesRecentes = _activitesRecentes.sublist(0, 5);
    }

    setState(() {
      _notificationCount = dashboardProvider.notificationCount;
      _notificationsList = dashboardProvider.notifications;
      _animationController.forward();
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

  String _formatAmount(double amount) {
    return NumberFormat('#,##0', 'fr_FR').format(amount) + ' Ar';
  }

  String _formatNotificationDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inDays > 0) {
        return 'Il y a ${diff.inDays} jour(s)';
      } else if (diff.inHours > 0) {
        return 'Il y a ${diff.inHours} heure(s)';
      } else if (diff.inMinutes > 0) {
        return 'Il y a ${diff.inMinutes} minute(s)';
      } else {
        return 'À l\'instant';
      }
    } catch (e) {
      return dateStr;
    }
  }

  // ============================================================
  // DIALOGUE NOTIFICATIONS - AVEC "TOUT LIRE" ET "SUPPRIMER TOUTES"
  // ============================================================
  void _showNotificationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          List<Map<String, dynamic>> filteredNotifications = [];
          if (_notificationFilter == 'toutes') {
            filteredNotifications = _notificationsList;
          } else if (_notificationFilter == 'non_lues') {
            filteredNotifications = _notificationsList.where((n) => n['etat'] == false).toList();
          } else if (_notificationFilter == 'alertes') {
            filteredNotifications = _notificationsList
                .where((n) => n['type'] == 'warning' || n['type'] == 'danger')
                .toList();
          } else if (_notificationFilter == 'informations') {
            filteredNotifications = _notificationsList
                .where((n) => n['type'] == 'success' || n['type'] == 'info')
                .toList();
          }

          int nonLuesCount = _notificationsList.where((n) => n['etat'] == false).length;

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            backgroundColor: cardBgAlt,
            child: Container(
              width: double.maxFinite,
              constraints: BoxConstraints(
                maxWidth: 500,
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ✅ HEADER
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardBg,
                      border: Border(
                        bottom: BorderSide(color: borderColor, width: 1),
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: primaryText.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.notifications,
                            color: primaryText,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Notifications',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                            ),
                          ),
                        ),
                        // ✅ Bouton Tout lire
                        if (nonLuesCount > 0)
                          GestureDetector(
                            onTap: () {
                              setStateDialog(() {
                                for (var notif in _notificationsList) {
                                  notif['etat'] = true;
                                }
                                _notificationCount = 0;
                              });
                              // ✅ Notification de succès
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✅ Toutes les notifications ont été marquées comme lues'),
                                  backgroundColor: turquoiseColor,
                                  duration: Duration(seconds: 2),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(Radius.circular(10)),
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: blueColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: blueColor.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.done_all,
                                    color: blueColor,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Tout lire',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: blueColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        // ✅ Bouton Supprimer toutes
                        if (_notificationsList.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _showDeleteAllConfirmDialog(context, setStateDialog);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: errorColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: errorColor.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.delete_sweep,
                                    color: errorColor,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Supprimer toutes',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: errorColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close,
                            color: secondaryText,
                            size: 22,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                  // ✅ FILTRES
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    color: cardBgAlt,
                    child: Row(
                      children: [
                        _buildFilterButton(
                          label: 'Toutes',
                          count: _notificationsList.length,
                          isSelected: _notificationFilter == 'toutes',
                          color: blueColor,
                          onTap: () {
                            setStateDialog(() {
                              _notificationFilter = 'toutes';
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildFilterButton(
                          label: 'Non lues',
                          count: nonLuesCount,
                          isSelected: _notificationFilter == 'non_lues',
                          color: warningColor,
                          onTap: () {
                            setStateDialog(() {
                              _notificationFilter = 'non_lues';
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildFilterButton(
                          label: 'Alertes',
                          count: _notificationsList
                              .where((n) => n['type'] == 'warning' || n['type'] == 'danger')
                              .length,
                          isSelected: _notificationFilter == 'alertes',
                          color: errorColor,
                          onTap: () {
                            setStateDialog(() {
                              _notificationFilter = 'alertes';
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildFilterButton(
                          label: 'Infos',
                          count: _notificationsList
                              .where((n) => n['type'] == 'success' || n['type'] == 'info')
                              .length,
                          isSelected: _notificationFilter == 'informations',
                          color: turquoiseColor,
                          onTap: () {
                            setStateDialog(() {
                              _notificationFilter = 'informations';
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  // ✅ COMPTEUR
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    color: cardBgAlt,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${filteredNotifications.length} notification(s)',
                          style: TextStyle(
                            fontSize: 13,
                            color: secondaryText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (_notificationFilter != 'toutes')
                          GestureDetector(
                            onTap: () {
                              setStateDialog(() {
                                _notificationFilter = 'toutes';
                              });
                            },
                            child: Text(
                              'Voir toutes',
                              style: TextStyle(
                                fontSize: 12,
                                color: blueColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // ✅ LISTE DES NOTIFICATIONS
                  Expanded(
                    child: Container(
                      color: cardBgAlt,
                      child: filteredNotifications.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.notifications_off,
                                    size: 64,
                                    color: secondaryText,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Aucune notification',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: filteredNotifications.length,
                              itemBuilder: (context, index) {
                                final notif = filteredNotifications[index];
                                final type = notif['type'] ?? 'info';
                                final message = notif['message'] ?? 'Notification';
                                final date = notif['date'] ?? DateTime.now().toIso8601String();
                                final isLu = notif['etat'] == true;
                                final details = notif['details'] ?? '';

                                IconData icon;
                                Color iconColor;
                                Color bgColor;
                                String typeLabel;
                                Color dotColor;

                                switch (type) {
                                  case 'success':
                                    icon = Icons.check_circle;
                                    iconColor = turquoiseColor;
                                    bgColor = turquoiseColor.withOpacity(0.1);
                                    typeLabel = 'Validé';
                                    dotColor = turquoiseColor;
                                    break;
                                  case 'danger':
                                    icon = Icons.error;
                                    iconColor = errorColor;
                                    bgColor = errorColor.withOpacity(0.1);
                                    typeLabel = 'Erreur';
                                    dotColor = errorColor;
                                    break;
                                  case 'warning':
                                    icon = Icons.warning;
                                    iconColor = warningColor;
                                    bgColor = warningColor.withOpacity(0.1);
                                    typeLabel = 'Action requise';
                                    dotColor = warningColor;
                                    break;
                                  default:
                                    icon = Icons.info;
                                    iconColor = blueColor;
                                    bgColor = blueColor.withOpacity(0.08);
                                    typeLabel = 'Information';
                                    dotColor = blueColor;
                                }

                                return GestureDetector(
                                  onTap: () {
                                    if (!isLu) {
                                      setStateDialog(() {
                                        filteredNotifications[index]['etat'] = true;
                                        _notificationCount = _notificationCount > 0 ? _notificationCount - 1 : 0;
                                      });
                                    }
                                    _showNotificationDetailDialog(context, notif);
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: isLu ? cardBg : primaryText.withOpacity(0.04),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isLu ? borderColor : primaryText.withOpacity(0.1),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: bgColor,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Icon(icon, color: iconColor, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                message,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: primaryText,
                                                ),
                                              ),
                                              if (details.isNotEmpty)
                                                Text(
                                                  details,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: secondaryText,
                                                  ),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      color: dotColor,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: bgColor,
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      typeLabel,
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.w600,
                                                        color: iconColor,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    _formatNotificationDate(date),
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: secondaryText,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!isLu)
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: blueColor,
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: blueColor.withOpacity(0.4),
                                                  blurRadius: 6,
                                                  spreadRadius: 2,
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                  // ✅ FOOTER
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      border: Border(
                        top: BorderSide(color: borderColor, width: 1),
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${filteredNotifications.length} notification(s)',
                          style: TextStyle(
                            fontSize: 13,
                            color: secondaryText,
                          ),
                        ),
                        Row(
                          children: [
                            if (!_notificationsList.every((n) => n['etat'] == true) && _notificationsList.isNotEmpty)
                              TextButton(
                                onPressed: () {
                                  setStateDialog(() {
                                    for (var notif in _notificationsList) {
                                      notif['etat'] = true;
                                    }
                                    _notificationCount = 0;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('✅ Toutes les notifications ont été marquées comme lues'),
                                      backgroundColor: turquoiseColor,
                                      duration: Duration(seconds: 2),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.all(Radius.circular(10)),
                                      ),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  backgroundColor: blueColor.withOpacity(0.08),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                ),
                                child: Text(
                                  'Tout lire',
                                  style: TextStyle(
                                    color: blueColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            if (!_notificationsList.every((n) => n['etat'] == true) && _notificationsList.isNotEmpty)
                              const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                backgroundColor: blueColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              ),
                              child: Text(
                                'Fermer',
                                style: TextStyle(
                                  color: textWhite,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ✅ Dialogue de confirmation pour supprimer toutes les notifications
  void _showDeleteAllConfirmDialog(BuildContext context, StateSetter setStateDialog) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: cardBg,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: errorColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Confirmer la suppression',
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
            Text(
              'Êtes-vous sûr de vouloir supprimer toutes les notifications ?',
              style: TextStyle(
                fontSize: 14,
                color: secondaryText,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: errorColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: errorColor.withOpacity(0.15),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: errorColor,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cette action est irréversible. Toutes les notifications seront définitivement supprimées.',
                      style: TextStyle(
                        fontSize: 12,
                        color: errorColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: Text(
              'Annuler',
              style: TextStyle(
                color: secondaryText,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setStateDialog(() {
                _notificationsList.clear();
                _notificationCount = 0;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🗑️ Toutes les notifications ont été supprimées'),
                  backgroundColor: errorColor,
                  duration: Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: errorColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            ),
            child: const Text(
              'Supprimer toutes',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton({
    required String label,
    required int count,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? color : borderColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? color : secondaryText,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? color : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count > 9 ? '9+' : '$count',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? textWhite : secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationDetailDialog(BuildContext context, Map<String, dynamic> notif) {
    final type = notif['type'] ?? 'info';
    final message = notif['message'] ?? 'Notification';
    final date = notif['date'] ?? DateTime.now().toIso8601String();
    final details = notif['details'] ?? '';

    IconData icon;
    Color iconColor;
    Color bgColor;
    String typeLabel;

    switch (type) {
      case 'success':
        icon = Icons.check_circle;
        iconColor = turquoiseColor;
        bgColor = turquoiseColor.withOpacity(0.1);
        typeLabel = 'Validé';
        break;
      case 'danger':
        icon = Icons.error;
        iconColor = errorColor;
        bgColor = errorColor.withOpacity(0.1);
        typeLabel = 'Erreur';
        break;
      case 'warning':
        icon = Icons.warning;
        iconColor = warningColor;
        bgColor = warningColor.withOpacity(0.1);
        typeLabel = 'Action requise';
        break;
      default:
        icon = Icons.info;
        iconColor = blueColor;
        bgColor = blueColor.withOpacity(0.08);
        typeLabel = 'Information';
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: cardBg,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Détail de la notification',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                typeLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: iconColor,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: primaryText,
              ),
            ),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                details,
                style: TextStyle(
                  fontSize: 14,
                  color: secondaryText,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              '📅 ${_formatNotificationDate(date)}',
              style: TextStyle(
                fontSize: 12,
                color: secondaryText,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              backgroundColor: primaryText.withOpacity(0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Text(
              'Fermer',
              style: TextStyle(
                color: primaryText,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final dashboardProvider = context.watch<DashboardProvider>();
    final user = authProvider.user;
    final isSmallScreen = ResponsiveUtils.isSmallScreen(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return Container(
      color: bgColor,
      child: SafeArea(
        child: Column(
          children: [
            if (!isDesktop)
              _buildHeader(context, user, isSmallScreen),
            _buildFilterBar(isSmallScreen),
            Expanded(
              child: dashboardProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: blueColor,
                      ),
                    )
                  : FadeTransition(
                      opacity: _fadeAnimation,
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildWelcomeMessage(user, isSmallScreen),
                            const SizedBox(height: 16),
                            _buildSummaryCards(isSmallScreen),
                            const SizedBox(height: 16),
                            _buildSectionTitle('APERÇU GÉNÉRAL', isSmallScreen),
                            const SizedBox(height: 8),
                            _buildOverviewCards(isSmallScreen),
                            const SizedBox(height: 16),
                            _buildSectionTitle("INDICATEURS D'EXÉCUTION BUDGÉTAIRES", isSmallScreen),
                            const SizedBox(height: 8),
                            _buildExecutionChart(isSmallScreen),
                            const SizedBox(height: 16),
                            _buildSectionTitleWithButton(isSmallScreen),
                            const SizedBox(height: 8),
                            _buildRecentActivities(isSmallScreen),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
            ),
            if (!isDesktop)
              _buildCustomFooter(isSmallScreen),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================
  Widget _buildHeader(BuildContext context, dynamic user, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: headerBg,
      child: Row(
        children: [
          Builder(
            builder: (context) => GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: textWhite.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.menu, color: textWhite, size: 24),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.home,
            color: textWhite,
            size: isSmallScreen ? 18 : 20,
          ),
          const SizedBox(width: 8),
          Text(
            'Accueil',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 22,
              fontWeight: FontWeight.bold,
              color: textWhite,
            ),
          ),
          const Spacer(),
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  _showNotificationDialog(context);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: textWhite.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: textWhite.withOpacity(0.15),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: textWhite,
                    size: 22,
                  ),
                ),
              ),
              if (_notificationCount > 0)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: errorColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      _notificationCount > 9 ? '9+' : '$_notificationCount',
                      style: const TextStyle(
                        color: textWhite,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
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
  // FILTER BAR
  // ============================================================
  Widget _buildFilterBar(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 8 : 16, vertical: 6),
      color: cardBg,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: primaryText.withOpacity(0.08),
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
                  fontSize: isSmallScreen ? 11 : 13,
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
                      annee,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 11 : 13,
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: primaryText.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: primaryText.withOpacity(0.2),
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
                  color: primaryText,
                ),
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: primaryText,
                  size: isSmallScreen ? 18 : 22,
                ),
                items: _mois.map((String mois) {
                  return DropdownMenuItem<String>(
                    value: mois,
                    child: Text(
                      mois,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 11 : 13,
                        color: primaryText,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedMois = newValue;
                    });
                    _loadData();
                  }
                },
              ),
            ),
          ),
          const Spacer(),
          if (_selectedMois != 'Tous')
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
  // SECTION TITLE
  // ============================================================
  Widget _buildSectionTitle(String title, bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: blueColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: primaryText,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE AVEC BOUTON "VOIR TOUS"
  // ============================================================
  Widget _buildSectionTitleWithButton(bool isSmallScreen) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: blueColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Dernières opérations',
            style: TextStyle(
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: primaryText,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const transactions.TransactionsScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: blueColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: blueColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Text(
                'Voir tous',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: blueColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MESSAGE DE BIENVENUE
  // ============================================================
  Widget _buildWelcomeMessage(dynamic user, bool isSmallScreen) {
    String displayName;
    if (user != null) {
      if (user.prenom != null && user.prenom!.isNotEmpty) {
        displayName = user.prenom!;
      } else if (user.nom != null && user.nom!.isNotEmpty) {
        displayName = user.nom!;
      } else {
        displayName = user.displayName ?? 'Utilisateur';
      }
    } else {
      displayName = 'Utilisateur';
    }
    
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder, width: 1),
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
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: primaryText,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: primaryText.withOpacity(0.2),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textWhite,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenue, $displayName',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: turquoiseColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'En ligne',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 12 : 13,
                        color: turquoiseColor,
                        fontWeight: FontWeight.w500,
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
  // DEUX CARTES SOMMAIRES
  // ============================================================
  Widget _buildSummaryCards(bool isSmallScreen) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            title: 'Crédit initial',
            value: _formatAmount(_creditInitialTotal),
            icon: Icons.account_balance,
            color: blueColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            title: 'Crédit actuel',
            value: _formatAmount(_creditActuelTotal),
            icon: Icons.money_off,
            color: turquoiseColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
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
                  color: textWhite.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: textWhite, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: textWhite,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textWhite,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 4 PETITES CARTES D'APERÇU - Fond #F7F9FC
  // ============================================================
  Widget _buildOverviewCards(bool isSmallScreen) {
    final gridColumns = ResponsiveUtils.getGridColumns(context);
    
    return GridView.count(
      crossAxisCount: gridColumns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _buildOverviewCard(
          title: 'Comptes',
          value: '$_totalComptes',
          valueColor: blueColor,
          icon: Icons.account_balance,
          iconColor: blueColor,
          borderColor: blueColor,
          subtitle: '',
        ),
        _buildOverviewCard(
          title: 'Engagés',
          value: '${_tauxEngagement.toStringAsFixed(1)}%',
          valueColor: orangeColor,
          icon: Icons.trending_up,
          iconColor: orangeColor,
          borderColor: orangeColor,
          subtitle: _formatAmount(_totalEngage),
          subtitleColor: orangeColor,
        ),
        _buildOverviewCard(
          title: 'Liquidés',
          value: '${_tauxLiquidation.toStringAsFixed(1)}%',
          valueColor: purpleColor,
          icon: Icons.payments,
          iconColor: purpleColor,
          borderColor: purpleColor,
          subtitle: _formatAmount(_totalLiquide),
          subtitleColor: purpleColor,
        ),
        _buildOverviewCard(
          title: 'Exécution',
          value: '${_tauxExecution.toStringAsFixed(1)}%',
          valueColor: greenColor,
          icon: Icons.speed,
          iconColor: greenColor,
          borderColor: greenColor,
          subtitle: '',
        ),
      ],
    );
  }

  Widget _buildOverviewCard({
    required String title,
    required String value,
    Color valueColor = primaryText,
    required IconData icon,
    required Color iconColor,
    required Color borderColor,
    String subtitle = '',
    Color subtitleColor = secondaryText,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBgAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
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
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 20),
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
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: valueColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: secondaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: subtitleColor,
                      fontWeight: FontWeight.w400,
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
  // GRAPHIQUE EN ROND - Fond #F7F9FC
  // ============================================================
  Widget _buildExecutionChart(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
      decoration: BoxDecoration(
        color: cardBgAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder, width: 1),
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
                _buildLegendItem('Engagement', _tauxEngagement, orangeColor),
                const SizedBox(height: 12),
                _buildLegendItem('Liquidation', _tauxLiquidation, purpleColor),
                const SizedBox(height: 12),
                _buildLegendItem('Exécution', _tauxExecution, greenColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonutChart(bool isSmallScreen) {
    return SizedBox(
      width: isSmallScreen ? 100 : 140,
      height: isSmallScreen ? 100 : 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: isSmallScreen ? 100 : 140,
            height: isSmallScreen ? 100 : 140,
            child: CircularProgressIndicator(
              value: _tauxExecution / 100,
              strokeWidth: isSmallScreen ? 12 : 16,
              backgroundColor: borderColor,
              valueColor: AlwaysStoppedAnimation<Color>(greenColor),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${_tauxExecution.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 22,
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
              Text(
                'Exécution',
                style: TextStyle(
                  fontSize: isSmallScreen ? 9 : 11,
                  color: secondaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, double value, Color color) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 20,
          height: 2,
          color: color.withOpacity(0.3),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$label: ${value.toStringAsFixed(1)}%',
            style: const TextStyle(
              fontSize: 14,
              color: primaryText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ACTIVITÉS RÉCENTES - Fond #F7F9FC
  // ============================================================
  Widget _buildRecentActivities(bool isSmallScreen) {
    if (_activitesRecentes.isEmpty) {
      return Container(
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        decoration: BoxDecoration(
          color: cardBgAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.inbox, size: 48, color: secondaryText),
              const SizedBox(height: 8),
              Text(
                'Aucune activité récente',
                style: TextStyle(
                  fontSize: 16,
                  color: secondaryText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: cardBgAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder, width: 1),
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
        children: _activitesRecentes.map((activity) {
          final montant = _toDouble(activity['montant']);
          final date = activity['date'] ?? '';
          final numCompte = activity['num_compte'] ?? 'N/A';
          final nomCompte = activity['nom_compte'] ?? 'Sans nom';
          final statut = activity['statut'] ?? 'en_attente';
          final type = activity['type'] ?? 'transaction';
          final annee = activity['annee'] ?? '2026';
          
          Color typeBgColor;
          String typeLabel;
          Color typeColor;
          if (type == 'engagement') {
            typeBgColor = orangeColor.withOpacity(0.1);
            typeLabel = 'ENG';
            typeColor = orangeColor;
          } else if (type == 'liquidation') {
            typeBgColor = purpleColor.withOpacity(0.1);
            typeLabel = 'LIQ';
            typeColor = purpleColor;
          } else {
            typeBgColor = blueColor.withOpacity(0.1);
            typeLabel = 'TRX';
            typeColor = blueColor;
          }
          
          Color bgColor;
          Color textColor;
          String statutLabel;
          
          if (statut == 'approuve' || statut == 'validé') {
            bgColor = turquoiseColor.withOpacity(0.1);
            textColor = turquoiseColor;
            statutLabel = 'Validé';
          } else if (statut == 'en_attente') {
            bgColor = warningColor.withOpacity(0.1);
            textColor = warningColor;
            statutLabel = 'En attente';
          } else if (statut == 'rejeté' || statut == 'refusé') {
            bgColor = errorColor.withOpacity(0.1);
            textColor = errorColor;
            statutLabel = 'Rejeté';
          } else {
            bgColor = borderColor;
            textColor = secondaryText;
            statutLabel = statut;
          }

          return Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: borderColor,
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: typeBgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    type == 'engagement' ? Icons.trending_up : 
                    type == 'liquidation' ? Icons.payments : Icons.swap_horiz,
                    color: typeColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$numCompte - $nomCompte',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: isSmallScreen ? 14 : 15,
                          color: primaryText,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: typeBgColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '$typeLabel-$annee',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 10 : 11,
                                color: typeColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            date,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 11 : 12,
                              color: secondaryText,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              statutLabel,
                              style: TextStyle(
                                fontSize: isSmallScreen ? 10 : 11,
                                color: textColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatAmount(montant),
                  style: TextStyle(
                    fontSize: isSmallScreen ? 15 : 17,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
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
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) {
            // Déjà sur Accueil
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
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const PerformanceAnalyseScreen()),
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