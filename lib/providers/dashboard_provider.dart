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

  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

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
        return;
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.dashboardUrl}'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _dashboardData = data['data'];
        } else {
          _errorMessage = data['message'] ?? 'Erreur';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> _getToken() async {
    return _token;
  }

  void setToken(String token) {
    _token = token;
    notifyListeners();
  }

  // ✅ Méthodes utilitaires pour récupérer les indicateurs
  double get totalEngage {
    return _dashboardData?['budget']?['total_engage']?.toDouble() ?? 0;
  }

  double get totalLiquide {
    return _dashboardData?['budget']?['total_liquide']?.toDouble() ?? 0;
  }

  int get totalOperations {
    return _dashboardData?['transactions']?['total']?.toInt() ?? 0;
  }

  double get tauxMensuel {
    return _dashboardData?['budget']?['taux_execution']?.toDouble() ?? 0;
  }
}