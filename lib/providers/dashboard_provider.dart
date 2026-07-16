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

  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Getters pour les statistiques
  double get totalEngage => _totalEngage;
  double get totalLiquide => _totalLiquide;
  int get totalOperations => _totalOperations;
  double get tauxMensuel => _tauxMensuel;
  double get tauxEngagement => _tauxEngagement;
  double get tauxLiquidation => _tauxLiquidation;
  int get totalComptes => _totalComptes;

  // ✅ Méthode pour définir le token
  void setToken(String token) {
    _token = token;
    print('✅ DashboardProvider: Token défini');
    notifyListeners();
  }

  // ✅ Méthode pour obtenir le token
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
          print('✅ Dashboard chargé avec succès');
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

  // Extraire les statistiques du tableau de bord
  void _extractStats(Map<String, dynamic>? data) {
    if (data == null) return;

    // Budget
    final budget = data['budget'] as Map<String, dynamic>?;
    if (budget != null) {
      _totalEngage = _toDouble(budget['total_engage']);
      _totalLiquide = _toDouble(budget['total_liquide']);
      _tauxMensuel = _toDouble(budget['taux_execution']);
      _tauxEngagement = _toDouble(budget['taux_engagement']);
      _tauxLiquidation = _toDouble(budget['taux_liquidation']);
    }

    // Transactions
    final transactions = data['transactions'] as Map<String, dynamic>?;
    if (transactions != null) {
      _totalOperations = _toInt(transactions['total']);
    }

    // Comptes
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