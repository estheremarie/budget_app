// lib/providers/transaction_provider.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import '../config/api_config.dart';

class TransactionProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _transactions = [];
  List<Map<String, dynamic>> _historiqueTransactions = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  // ✅ Nouvelles listes pour engagements et liquidations
  List<Map<String, dynamic>> _engagements = [];
  List<Map<String, dynamic>> _liquidations = [];

  double _totalEngage = 0;
  double _totalLiquide = 0;
  int _totalOperations = 0;
  double _tauxMensuel = 0;
  double _tauxEngagement = 0;
  double _tauxLiquidation = 0;
  double _montantReste = 0;

  // ✅ Getters
  List<Map<String, dynamic>> get transactions => _transactions;
  List<Map<String, dynamic>> get historiqueTransactions => _historiqueTransactions;
  List<Map<String, dynamic>> get engagements => _engagements;
  List<Map<String, dynamic>> get liquidations => _liquidations;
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
    notifyListeners();
  }

  Future<String?> _getToken() async {
    if (_token != null && _token!.isNotEmpty) {
      return _token;
    }
    return null;
  }

  // ✅ Définir les engagements
  void setEngagements(List<Map<String, dynamic>> engagements) {
    _engagements = engagements;
    notifyListeners();
  }

  // ✅ Définir les liquidations
  void setLiquidations(List<Map<String, dynamic>> liquidations) {
    _liquidations = liquidations;
    notifyListeners();
  }

  // ✅ Ajouter un engagement
  void addEngagement(Map<String, dynamic> engagement) {
    _engagements.insert(0, engagement);
    notifyListeners();
  }

  // ✅ Ajouter une liquidation
  void addLiquidation(Map<String, dynamic> liquidation) {
    _liquidations.insert(0, liquidation);
    notifyListeners();
  }

  // ✅ CRÉER UN ENGAGEMENT
  Future<bool> createEngagement(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Simuler un appel API - Dans la vraie vie, vous feriez un appel HTTP
      // Pour l'instant, on ajoute localement
      final newEngagement = {
        'id': 'ENG-${DateTime.now().millisecondsSinceEpoch}',
        ...data,
        'created_at': DateTime.now().toIso8601String(),
      };
      _engagements.insert(0, newEngagement);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ CRÉER UNE LIQUIDATION
  Future<bool> createLiquidation(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newLiquidation = {
        'id': 'LIQ-${DateTime.now().millisecondsSinceEpoch}',
        ...data,
        'created_at': DateTime.now().toIso8601String(),
      };
      _liquidations.insert(0, newLiquidation);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ METTRE À JOUR UN ENGAGEMENT PAR COMPTE
  Future<bool> updateEngagementByCompte(String numCompte, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final index = _engagements.indexWhere((eng) => eng['compte'] == numCompte);
      if (index != -1) {
        _engagements[index] = {
          ..._engagements[index],
          ...data,
          'updated_at': DateTime.now().toIso8601String(),
        };
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ METTRE À JOUR UNE LIQUIDATION PAR COMPTE
  Future<bool> updateLiquidationByCompte(String numCompte, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final index = _liquidations.indexWhere((liq) => liq['compte'] == numCompte);
      if (index != -1) {
        _liquidations[index] = {
          ..._liquidations[index],
          ...data,
          'updated_at': DateTime.now().toIso8601String(),
        };
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ METTRE À JOUR LE STATUT D'UN ENGAGEMENT
  Future<bool> updateEngagementStatut(String id, String statut) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final index = _engagements.indexWhere((eng) => eng['id'] == id);
      if (index != -1) {
        _engagements[index]['statut'] = statut;
        _engagements[index]['date_validation'] = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ METTRE À JOUR LE STATUT D'UNE LIQUIDATION - NOUVELLE MÉTHODE AJOUTÉE
  Future<bool> updateLiquidationStatut(String id, String statut) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final index = _liquidations.indexWhere((liq) => liq['id'] == id);
      if (index != -1) {
        _liquidations[index]['statut'] = statut;
        _liquidations[index]['date_validation'] = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
        
        // Si la liquidation est validée, mettre à jour le montant liquidé dans l'engagement correspondant
        if (statut == 'validé') {
          final compte = _liquidations[index]['compte'];
          final montant = _toDouble(_liquidations[index]['montant']);
          await updateEngagementMontantLiquide(compte, montant);
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ METTRE À JOUR LE MONTANT D'UNE LIQUIDATION
  Future<bool> updateLiquidationMontant(String id, double montant, double taux) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final index = _liquidations.indexWhere((liq) => liq['id'] == id);
      if (index != -1) {
        _liquidations[index]['montant'] = montant;
        _liquidations[index]['taux_liquidation'] = taux;
        _liquidations[index]['date_validation'] = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
        
        // Si le montant est supérieur à 0, mettre à jour le statut
        if (montant > 0) {
          _liquidations[index]['statut'] = 'validé';
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ METTRE À JOUR LE MONTANT LIQUIDE DANS L'ENGAGEMENT
  Future<bool> updateEngagementMontantLiquide(String numCompte, double montantLiquide) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final index = _engagements.indexWhere((eng) => eng['compte'] == numCompte);
      if (index != -1) {
        _engagements[index]['montant_liquide'] = montantLiquide;
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ SUPPRIMER UN ENGAGEMENT PAR ID DE COMPTE
  Future<bool> deleteEngagementByCompteId(int compteId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _engagements.removeWhere((eng) => eng['compte_id'] == compteId);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ SUPPRIMER UNE LIQUIDATION PAR ID DE COMPTE
  Future<bool> deleteLiquidationByCompteId(int compteId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _liquidations.removeWhere((liq) => liq['compte_id'] == compteId);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ CHARGER LES TRANSACTIONS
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
          final List<dynamic> rawData = data['data'] ?? [];
          _transactions = rawData.map((e) => Map<String, dynamic>.from(e)).toList();
          _extractHistoriqueTransactions();
          _calculateStats();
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

  void _extractHistoriqueTransactions() {
    _historiqueTransactions = [];
    
    for (var transaction in _transactions) {
      final compteId = transaction['compte_id'];
      final numCompte = transaction['num_compte']?.toString() ?? 
                        transaction['compte_num']?.toString() ?? 
                        'N/A';
      final nomCompte = transaction['nom_compte']?.toString() ?? 
                        transaction['compte_nom']?.toString() ?? 
                        'Compte inconnu';
      
      final montantEngager = _toDouble(transaction['montant_engager'] ?? transaction['montant']);
      final montantLiquider = _toDouble(transaction['montant_liquider'] ?? transaction['montant_liquide']);
      
      String dateStr = transaction['date_transaction']?.toString() ?? 
                       transaction['date_creation']?.toString() ?? 
                       transaction['date']?.toString() ??
                       DateTime.now().toIso8601String();
      
      DateTime date;
      try {
        if (dateStr.contains('-') && dateStr.length >= 10) {
          final parts = dateStr.split('-');
          date = DateTime(
            int.parse(parts[0]), 
            int.parse(parts[1]), 
            int.parse(parts[2].substring(0, 2))
          );
        } else {
          date = DateTime.parse(dateStr);
        }
      } catch (e) {
        date = DateTime.now();
      }
      
      final String day = date.day.toString().padLeft(2, '0');
      final String month = date.month.toString().padLeft(2, '0');
      final String year = date.year.toString();
      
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
        'statut': transaction['statut']?.toString() ?? 'approuve',
        'admin_id': transaction['admin_id']?.toString() ?? 'Admin',
        'taux_engagement': _toDouble(transaction['taux_engagement']),
        'taux_execution': _toDouble(transaction['taux_execution']),
        'taux_liquidation': _toDouble(transaction['taux_liquidation']),
      });
    }
    
    _historiqueTransactions.sort((a, b) => 
      (b['date'] ?? '').compareTo(a['date'] ?? '')
    );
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
  }

  // ✅ CRÉER UNE TRANSACTION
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
        Uri.parse(ApiConfig.transactionsUrl),
        headers: ApiConfig.getHeaders(token),
        body: json.encode(data),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = json.decode(response.body);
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
          final errorData = json.decode(response.body);
          _errorMessage = errorData['message'] ?? 'Erreur ${response.statusCode}';
        } catch (e) {
          _errorMessage = 'Erreur ${response.statusCode}';
        }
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

  // ✅ APPOUVER UNE TRANSACTION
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