// lib/providers/transaction_provider.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';

class TransactionProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _transactions = [];
  List<Map<String, dynamic>> _historiqueTransactions = [];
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
  double _montantReste = 0;
  double _creditInitialTotal = 0;

  List<Map<String, dynamic>> get transactions => _transactions;
  List<Map<String, dynamic>> get historiqueTransactions => _historiqueTransactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  double get totalEngage => _totalEngage;
  double get totalLiquide => _totalLiquide;
  int get totalOperations => _totalOperations;
  double get tauxMensuel => _tauxMensuel;
  double get tauxEngagement => _tauxEngagement;
  double get tauxLiquidation => _tauxLiquidation;
  double get montantReste => _montantReste;

  void setToken(String token) {
    _token = token;
    print('✅ TransactionProvider: Token défini');
    notifyListeners();
  }

  Future<String?> _getToken() async {
    if (_token != null && _token!.isNotEmpty) {
      return _token;
    }
    print('⚠️ TransactionProvider: Token manquant');
    return null;
  }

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
        print('❌ ${_errorMessage}');
        return;
      }

      print('📡 Chargement des transactions...');
      final response = await http.get(
        Uri.parse('${ApiConfig.transactionsUrl}'),
        headers: ApiConfig.getHeaders(token),
      );

      print('📡 Transactions API Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List<dynamic> rawData = data['data'] ?? [];
          _transactions = rawData.map((e) => Map<String, dynamic>.from(e)).toList();
          
          _extractHistoriqueTransactions();
          _calculateStats();
          
          print('✅ ${_transactions.length} transactions chargées');
          print('📊 Total engagé: $_totalEngage, Total liquidé: $_totalLiquide');
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ Erreur loadTransactions: $e');
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void _extractHistoriqueTransactions() {
    _historiqueTransactions = [];
    
    for (var transaction in _transactions) {
      final compteId = transaction['compte_id'];
      final numCompte = transaction['num_compte']?.toString() ?? 
                        transaction['compte_numero']?.toString() ?? 
                        'N/A';
      final nomCompte = transaction['nom_compte']?.toString() ?? 
                        transaction['compte_nom']?.toString() ?? 
                        'Compte inconnu';
      
      final montantEngager = _toDouble(transaction['montant_engager'] ?? transaction['montant']);
      final montantLiquider = _toDouble(transaction['montant_liquider'] ?? transaction['montant_liquide']);
      
      final dateStr = transaction['date_transaction']?.toString() ?? 
                      transaction['date_creation']?.toString() ?? 
                      DateTime.now().toIso8601String();
      DateTime date;
      try {
        date = DateTime.parse(dateStr);
      } catch (e) {
        date = DateTime.now();
      }
      
      // ✅ Formatage manuel des dates sans utiliser intl
      final String day = date.day.toString().padLeft(2, '0');
      final String month = date.month.toString().padLeft(2, '0');
      final String year = date.year.toString();
      
      // Jours de la semaine et mois en français
      const weekdays = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
      const months = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 
                      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'];
      
      final weekday = weekdays[date.weekday - 1];
      final monthName = months[date.month - 1];
      
      _historiqueTransactions.add({
        'id': transaction['id'],
        'mois': '$day/$month/$year',
        'date': '$day/$month/$year',
        'date_complete': '$weekday $day $monthName $year',
        'montant': montantEngager,
        'montant_engager': montantEngager,
        'montant_liquider': montantLiquider,
        'reste_a_liquider': montantEngager - montantLiquider,
        'compte_id': compteId,
        'num_compte': numCompte,
        'nom_compte': nomCompte,
        'compte_info': '$numCompte - $nomCompte',
        'statut': transaction['statut']?.toString() ?? 'inconnu',
        'admin_id': transaction['admin_id']?.toString() ?? 'Admin',
        'taux_engagement': _toDouble(transaction['taux_engagement']),
        'taux_execution': _toDouble(transaction['taux_execution']),
        'taux_liquidation': _toDouble(transaction['taux_liquidation']),
      });
    }
    
    _historiqueTransactions.sort((a, b) => 
      (b['date'] ?? '').compareTo(a['date'] ?? '')
    );
    
    print('📊 ${_historiqueTransactions.length} transactions dans l\'historique');
  }

  void _calculateStats() {
    double totalEngage = 0;
    double totalLiquide = 0;
    int operations = 0;

    for (var transaction in _historiqueTransactions) {
      operations++;
      final engage = _toDouble(transaction['montant_engager']);
      final liquide = _toDouble(transaction['montant_liquider']);
      totalEngage += engage;
      totalLiquide += liquide;
    }

    _totalEngage = totalEngage;
    _totalLiquide = totalLiquide;
    _totalOperations = operations;
    
    final objectifEngagement = 1500000.0;
    if (totalEngage > 0) {
      _tauxEngagement = totalEngage / objectifEngagement;
      if (_tauxEngagement > 1) _tauxEngagement = 1;
    } else {
      _tauxEngagement = 0;
    }
    
    if (totalEngage > 0) {
      _tauxMensuel = totalLiquide / totalEngage;
      if (_tauxMensuel > 1) _tauxMensuel = 1;
    } else {
      _tauxMensuel = 0;
    }
    
    _tauxLiquidation = _tauxEngagement * _tauxMensuel;
    _montantReste = totalEngage - totalLiquide;
    
    print('📊 Stats calculées:');
    print('   Total engagé: $_totalEngage');
    print('   Total liquidé: $_totalLiquide');
    print('   Taux engagement: ${(_tauxEngagement * 100).toStringAsFixed(1)}%');
    print('   Taux exécution: ${(_tauxMensuel * 100).toStringAsFixed(1)}%');
    print('   Taux liquidation: ${(_tauxLiquidation * 100).toStringAsFixed(1)}%');
  }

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

      print('📤 Création d\'une transaction...');
      print('📦 Données: $data');
      
      final response = await http.post(
        Uri.parse(ApiConfig.transactionsUrl),
        headers: ApiConfig.getHeaders(token),
        body: json.encode(data),
      );

      print('📥 Status: ${response.statusCode}');
      
      final responseBody = response.body;
      print('📦 Réponse: $responseBody');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = json.decode(responseBody);
        if (responseData['success'] == true) {
          _isLoading = false;
          notifyListeners();
          await loadTransactions();
          return true;
        } else {
          _errorMessage = responseData['message'] ?? 'Erreur lors de la création';
        }
      } else {
        try {
          final errorData = json.decode(responseBody);
          _errorMessage = errorData['message'] ?? 'Erreur ${response.statusCode}';
        } catch (e) {
          _errorMessage = 'Erreur ${response.statusCode}';
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      print('❌ Erreur createTransaction: $e');
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> approveTransaction(int id) async {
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

      final response = await http.put(
        Uri.parse('${ApiConfig.transactionsUrl}/$id/approve'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          _isLoading = false;
          notifyListeners();
          await loadTransactions();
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
}