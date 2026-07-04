// lib/providers/transaction_provider.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';

class TransactionProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  // ✅ Statistiques calculées
  double _totalEngage = 0;
  double _totalLiquide = 0;
  int _totalOperations = 0;
  double _tauxMensuel = 0;

  List<Map<String, dynamic>> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // ✅ Getters pour les statistiques
  double get totalEngage => _totalEngage;
  double get totalLiquide => _totalLiquide;
  int get totalOperations => _totalOperations;
  double get tauxMensuel => _tauxMensuel;

  // Charger les transactions depuis l'API
  Future<void> loadTransactions() async {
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
        Uri.parse('${ApiConfig.transactionsUrl}'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _transactions = List<Map<String, dynamic>>.from(data['data']);
          _calculateStats(); // ✅ Calculer les statistiques
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement';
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

  // ✅ Calcul des statistiques
  void _calculateStats() {
    double totalEngage = 0;
    double totalLiquide = 0;
    int operations = 0;

    for (var transaction in _transactions) {
      final statut = transaction['statut']?.toString().toLowerCase() ?? '';
      
      // Compter uniquement les transactions approuvées/validées
      if (statut == 'approuve' || statut == 'valide' || statut == 'effectue') {
        operations++;
        totalEngage += _toDouble(transaction['montant_engager'] ?? transaction['montant']);
        totalLiquide += _toDouble(transaction['montant_liquider'] ?? transaction['montant'] * 0.75);
      }
    }

    _totalEngage = totalEngage;
    _totalLiquide = totalLiquide;
    _totalOperations = operations;
    
    // ✅ Taux d'exécution mensuel (moyenne par mois)
    if (_transactions.isNotEmpty && operations > 0) {
      _tauxMensuel = (totalLiquide / totalEngage) * 100;
    } else {
      _tauxMensuel = 0;
    }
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

  // Créer une transaction
  Future<bool> createTransaction(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        _errorMessage = 'Token d\'authentification manquant';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.transactionsUrl}'),
        headers: ApiConfig.getHeaders(token),
        body: json.encode(data),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          _isLoading = false;
          notifyListeners();
          await loadTransactions(); // Recharger
          return true;
        } else {
          _errorMessage = responseData['message'] ?? 'Erreur';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Récupérer le token
  Future<String?> _getToken() async {
    // À implémenter avec AuthProvider
    return null;
  }

  void setToken(String token) {
    _token = token;
    notifyListeners();
  }
}