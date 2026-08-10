// lib/providers/dashboard_provider.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';

class DashboardProvider extends ChangeNotifier {
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  // Statistiques calculées
  double _totalEngage = 0;
  double _totalLiquide = 0;
  int _totalOperations = 0;
  double _tauxMensuel = 0;
  double _tauxEngagement = 0;
  double _tauxLiquidation = 0;
  int _totalComptes = 0;

  // Historique et notifications
  List<Map<String, dynamic>> _historique = [];
  List<Map<String, dynamic>> _notifications = [];
  int _notificationCount = 0;

  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double get totalEngage => _totalEngage;
  double get totalLiquide => _totalLiquide;
  int get totalOperations => _totalOperations;
  double get tauxMensuel => _tauxMensuel;
  double get tauxEngagement => _tauxEngagement;
  double get tauxLiquidation => _tauxLiquidation;
  int get totalComptes => _totalComptes;

  List<Map<String, dynamic>> get historique => _historique;
  List<Map<String, dynamic>> get notifications => _notifications;
  int get notificationCount => _notificationCount;

  void setToken(String token) {
    _token = token;
    print('✅ DashboardProvider: Token défini');
    notifyListeners();
  }

  Future<String?> _getToken() async {
    if (_token != null && _token!.isNotEmpty) {
      return _token;
    }
    print('⚠️ DashboardProvider: Token manquant');
    return null;
  }

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        _errorMessage = 'Token d\'authentification manquant';
        _isLoading = false;
        notifyListeners();
        print('❌ ${_errorMessage}');
        return;
      }

      print('📡 Chargement du dashboard...');
      final response = await http.get(
        Uri.parse('${ApiConfig.dashboardUrl}'),
        headers: ApiConfig.getHeaders(token),
      );

      print('📡 Dashboard API Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _dashboardData = data['data'];
          _extractStats(_dashboardData);
          _extractHistorique(_dashboardData);
          _extractNotifications(_dashboardData);
          print('✅ Dashboard chargé avec succès');
          print('📬 ${_notificationCount} notifications non lues');
          print('📊 ${_historique.length} transactions dans l\'historique');
        } else {
          _errorMessage = data['message'] ?? 'Erreur';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ Erreur loadDashboard: $e');
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void _extractStats(Map<String, dynamic>? data) {
    if (data == null) return;

    final budget = data['budget'] as Map<String, dynamic>?;
    if (budget != null) {
      _totalEngage = _toDouble(budget['total_engage']);
      _totalLiquide = _toDouble(budget['total_liquide']);
      _tauxMensuel = _toDouble(budget['taux_execution']);
      _tauxEngagement = _toDouble(budget['taux_engagement']);
      _tauxLiquidation = _toDouble(budget['taux_liquidation']);
    }

    final transactions = data['transactions'] as Map<String, dynamic>?;
    if (transactions != null) {
      _totalOperations = _toInt(transactions['total']);
    }

    final comptes = data['comptes'] as Map<String, dynamic>?;
    if (comptes != null) {
      _totalComptes = _toInt(comptes['total']);
    }
    
    print('📊 Dashboard Stats:');
    print('   Total engagé: $_totalEngage');
    print('   Total liquidé: $_totalLiquide');
    print('   Taux engagement: ${(_tauxEngagement * 100).toStringAsFixed(1)}%');
    print('   Taux exécution: ${(_tauxMensuel * 100).toStringAsFixed(1)}%');
    print('   Taux liquidation: ${(_tauxLiquidation * 100).toStringAsFixed(1)}%');
  }

  // 🔥 METHODE CORRIGÉE : utilise date_transaction en priorité
  void _extractHistorique(Map<String, dynamic>? data) {
    _historique = [];
    if (data == null) return;

    final historiqueData = data['historique'] as List<dynamic>?;
    if (historiqueData != null && historiqueData.isNotEmpty) {
      for (var item in historiqueData) {
        // Priorité à date_transaction, sinon date
        String rawDate = item['date_transaction'] ?? item['date'] ?? '';
        String formattedDate = _formatDate(rawDate);
        String completeDate = item['date_complete'] ?? '';

        _historique.add({
          'id': item['id'],
          'date': formattedDate,
          'date_complete': completeDate,
          'montant_liquider': _toDouble(item['montant_liquider']),
          'num_compte': item['num_compte'] ?? 'N/A',
          'nom_compte': item['nom_compte'] ?? 'Compte inconnu',
        });
      }
      _historique.sort((a, b) => (b['date'] ?? '').compareTo(a['date'] ?? ''));
      print('📊 ${_historique.length} transactions dans l\'historique');
    }
  }

  // Fonction utilitaire pour formater YYYY-MM-DD en DD/MM/YYYY
  String _formatDate(String raw) {
    if (raw.isEmpty) return 'N/A';
    // Si déjà au format DD/MM/YYYY, retourner tel quel
    if (RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(raw)) return raw;
    // Essayer de parser YYYY-MM-DD
    try {
      final parts = raw.split('-');
      if (parts.length == 3) {
        return '${parts[2]}/${parts[1]}/${parts[0]}';
      }
    } catch (_) {}
    return raw;
  }

  void _extractNotifications(Map<String, dynamic>? data) {
    _notifications = [];
    _notificationCount = 0;
    if (data == null) return;

    final notificationsData = data['notifications'] as List<dynamic>?;
    if (notificationsData != null) {
      for (var item in notificationsData) {
        _notifications.add({
          'id': item['id'],
          'message': item['message'] ?? '',
          'type': item['type'] ?? 'info',
          'date': item['date'] ?? DateTime.now().toIso8601String(),
          'lien': item['lien'] ?? '',
          'details': item['details'],
          'etat': false
        });
      }
    }
    _notificationCount = _toInt(data['notificationCount']);
    print('📬 $_notificationCount notifications non lues');
  }

  Future<bool> markNotificationAsRead(int id) async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) return false;

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/notifications/$id/read'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        await loadDashboard();
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Erreur markNotificationAsRead: $e');
      return false;
    }
  }

  Future<bool> markAllNotificationsAsRead() async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) return false;

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/notifications/read-all'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        await loadDashboard();
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Erreur markAllNotificationsAsRead: $e');
      return false;
    }
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(',', '.').trim();
      if (cleaned.isEmpty) return 0.0;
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
}