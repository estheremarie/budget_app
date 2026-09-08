// lib/providers/dashboard_provider.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class DashboardProvider extends ChangeNotifier {
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  // Données du tableau de bord
  int _totalComptes = 0;
  double _creditInitial = 0.0;
  double _creditActuel = 0.0;
  double _totalEngage = 0.0;
  double _totalLiquide = 0.0;
  double _tauxEngagement = 0.0;
  double _tauxLiquidation = 0.0;
  double _tauxExecution = 0.0;
  int _totalTransactions = 0;
  
  List<Map<String, dynamic>> _historique = [];
  List<Map<String, dynamic>> _notifications = [];
  int _notificationCount = 0;

  // Données des comptes
  List<Map<String, dynamic>> _comptes = [];
  List<Map<String, dynamic>> _engagements = [];
  List<Map<String, dynamic>> _liquidations = [];
  
  // Données mensuelles pour le graphique
  List<String> _moisLabels = ['Juin', 'Juillet', 'Août', 'Sept', 'Oct', 'Nov', 'Déc'];
  List<double> _engagementsMensuels = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
  List<double> _liquidationsMensuels = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalComptes => _totalComptes;
  double get creditInitial => _creditInitial;
  double get creditActuel => _creditActuel;
  double get totalEngage => _totalEngage;
  double get totalLiquide => _totalLiquide;
  double get tauxEngagement => _tauxEngagement;
  double get tauxLiquidation => _tauxLiquidation;
  double get tauxExecution => _tauxExecution;
  int get totalTransactions => _totalTransactions;
  List<Map<String, dynamic>> get historique => _historique;
  List<Map<String, dynamic>> get notifications => _notifications;
  int get notificationCount => _notificationCount;
  List<Map<String, dynamic>> get comptes => _comptes;
  List<Map<String, dynamic>> get engagements => _engagements;
  List<Map<String, dynamic>> get liquidations => _liquidations;
  List<String> get moisLabels => _moisLabels;
  List<double> get engagementsMensuels => _engagementsMensuels;
  List<double> get liquidationsMensuels => _liquidationsMensuels;

  void setToken(String token) {
    _token = token;
    notifyListeners();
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

  // ============================================================
  // CHARGER TOUTES LES DONNEES DU DASHBOARD
  // ============================================================
  Future<void> loadDashboard() async {
    if (_token == null || _token!.isEmpty) {
      _errorMessage = 'Token non disponible';
      _utiliserDonneesDemo();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/dashboard'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
      );

      print('📡 Dashboard API Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final dashboardData = data['data'];
          
          _totalComptes = dashboardData['total_comptes'] ?? 0;
          _creditInitial = _toDouble(dashboardData['credit_initial']);
          _creditActuel = _toDouble(dashboardData['credit_actuel']);
          _totalEngage = _toDouble(dashboardData['total_engage']);
          _totalLiquide = _toDouble(dashboardData['total_liquide']);
          _tauxEngagement = _toDouble(dashboardData['taux_engagement']);
          _tauxLiquidation = _toDouble(dashboardData['taux_liquidation']);
          _tauxExecution = _toDouble(dashboardData['taux_execution']);
          _totalTransactions = dashboardData['total_transactions'] ?? 0;
          
          _historique = List<Map<String, dynamic>>.from(dashboardData['historique'] ?? []);
          _notifications = List<Map<String, dynamic>>.from(dashboardData['notifications'] ?? []);
          _notificationCount = dashboardData['notification_count'] ?? 0;
          
          _comptes = List<Map<String, dynamic>>.from(dashboardData['comptes'] ?? []);
          
          final engagementsData = dashboardData['engagements'] ?? [];
          _engagements = List<Map<String, dynamic>>.from(engagementsData);
          
          // Pour les liquidations, on utilise les mêmes données avec un type différent
          _liquidations = List<Map<String, dynamic>>.from(engagementsData);
          
          // Données mensuelles
          final mensuelles = dashboardData['donnees_mensuelles'] ?? {};
          if (mensuelles['mois'] != null) {
            _moisLabels = List<String>.from(mensuelles['mois'] ?? _moisLabels);
          }
          if (mensuelles['engagements'] != null) {
            _engagementsMensuels = List<double>.from(mensuelles['engagements'] ?? _engagementsMensuels);
          }
          if (mensuelles['liquidations'] != null) {
            _liquidationsMensuels = List<double>.from(mensuelles['liquidations'] ?? _liquidationsMensuels);
          }
          
          print('✅ Dashboard chargé avec succès');
          print('📊 Comptes: $_totalComptes, Engagements: $_totalEngage, Liquidations: $_totalLiquide');
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement';
          _utiliserDonneesDemo();
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
        _utiliserDonneesDemo();
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur de connexion: $e';
      print('❌ Erreur loadDashboard: $e');
      _utiliserDonneesDemo();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ============================================================
  // DONNEES DE DEMONSTRATION (FALLBACK)
  // ============================================================
  void _utiliserDonneesDemo() {
    print('⚠️ Utilisation des données de démonstration');
    
    _totalComptes = 3;
    _creditInitial = 1500000.0;
    _creditActuel = 1050000.0;
    _totalEngage = 450000.0;
    _totalLiquide = 250000.0;
    _tauxEngagement = 30.0;
    _tauxLiquidation = 55.6;
    _tauxExecution = 55.6;
    _totalTransactions = 8;
    
    _comptes = [
      {'id': 1, 'num_compte': '6561', 'nom_compte': 'Frais de soins médicaux', 'credit_initial': 500000.0, 'credit_actuel': 350000.0, 'taux_global': 30.0},
      {'id': 2, 'num_compte': '6562', 'nom_compte': 'Frais de transport', 'credit_initial': 500000.0, 'credit_actuel': 300000.0, 'taux_global': 40.0},
      {'id': 3, 'num_compte': '6563', 'nom_compte': 'Frais de restauration', 'credit_initial': 500000.0, 'credit_actuel': 400000.0, 'taux_global': 20.0},
    ];
    
    _engagements = [
      {'id': 'ENG-2026-0001', 'date': '14/08/2026', 'compte': '6561', 'nom_compte': 'Frais de soins médicaux', 'montant': 150000.0, 'statut': 'validé'},
      {'id': 'ENG-2026-0002', 'date': '13/08/2026', 'compte': '6562', 'nom_compte': 'Frais de transport', 'montant': 200000.0, 'statut': 'validé'},
      {'id': 'ENG-2026-0003', 'date': '12/08/2026', 'compte': '6563', 'nom_compte': 'Frais de restauration', 'montant': 100000.0, 'statut': 'en_attente'},
    ];
    
    _liquidations = [
      {'id': 'LIQ-2026-0001', 'date': '14/08/2026', 'compte': '6561', 'nom_compte': 'Frais de soins médicaux', 'montant': 120000.0, 'statut': 'validé'},
      {'id': 'LIQ-2026-0002', 'date': '13/08/2026', 'compte': '6562', 'nom_compte': 'Frais de transport', 'montant': 150000.0, 'statut': 'validé'},
      {'id': 'LIQ-2026-0003', 'date': '12/08/2026', 'compte': '6563', 'nom_compte': 'Frais de restauration', 'montant': 80000.0, 'statut': 'en_attente'},
    ];
    
    _moisLabels = ['Juin', 'Juillet', 'Août', 'Sept', 'Oct', 'Nov', 'Déc'];
    _engagementsMensuels = [1.70, 1.85, 2.05, 1.75, 1.35, 1.18, 1.45];
    _liquidationsMensuels = [1.30, 1.25, 1.45, 1.25, 1.15, 0.65, 1.30];
    
    _historique = [
      {'id': 1, 'num_compte': '6561', 'nom_compte': 'Frais de soins médicaux', 'montant': 150000.0, 'date': '14/08/2026', 'statut': 'approuve'},
      {'id': 2, 'num_compte': '6562', 'nom_compte': 'Frais de transport', 'montant': 200000.0, 'date': '13/08/2026', 'statut': 'approuve'},
      {'id': 3, 'num_compte': '6563', 'nom_compte': 'Frais de restauration', 'montant': 100000.0, 'date': '12/08/2026', 'statut': 'en_attente'},
    ];
    
    _notificationCount = 2;
    _notifications = [
      {'id': 1, 'message': 'Nouvel engagement créé pour le compte 6561', 'date': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(), 'type': 'success', 'etat': false},
      {'id': 2, 'message': 'Liquidation validée pour le compte 6562', 'date': DateTime.now().subtract(const Duration(hours: 5)).toIso8601String(), 'type': 'info', 'etat': true},
    ];
    
    notifyListeners();
  }

  // ============================================================
  // AUTRES METHODES
  // ============================================================
  
  Future<void> loadIndicateurs() async {
    // Déjà inclus dans loadDashboard()
  }

  Future<void> loadHistoriqueTransactions({String periode = '7'}) async {
    // Déjà inclus dans loadDashboard()
  }

  Future<void> loadNotifications() async {
    // Déjà inclus dans loadDashboard()
  }

  Future<void> markAllNotificationsAsRead() async {
    if (_token == null || _token!.isEmpty) return;

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/dashboard/notifications/marquer_tout_lu'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        _notificationCount = 0;
        _notifications = [];
        notifyListeners();
      }
    } catch (e) {
      print('❌ Erreur markAllNotificationsAsRead: $e');
    }
  }

  // Rafraîchir les données depuis le backend
  Future<void> refreshAll() async {
    await loadDashboard();
  }

  Future<void> refreshAllWithBackend({String annee = '2026'}) async {
    await loadDashboard();
  }

  void clearData() {
    _comptes.clear();
    _engagements.clear();
    _liquidations.clear();
    _historique.clear();
    _notifications.clear();
    _totalComptes = 0;
    _creditInitial = 0.0;
    _creditActuel = 0.0;
    _totalEngage = 0.0;
    _totalLiquide = 0.0;
    _tauxEngagement = 0.0;
    _tauxLiquidation = 0.0;
    _tauxExecution = 0.0;
    _notificationCount = 0;
    notifyListeners();
  }
}