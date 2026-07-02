// lib/providers/compte_provider.dart
import 'package:flutter/material.dart';

class CompteProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _comptes = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _stats;

  List<Map<String, dynamic>> get comptes => _comptes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get stats => _stats;

  // Methode pour charger les comptes
  Future<void> loadComptes({String? annee}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Simule un chargement depuis une API ou une base de donnees
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Exemple de donnees
      _comptes = [
        {
          'id': 1,
          'num_compte': '6561',
          'nom_compte': 'Frais de soins medicaux',
          'credit_initial': 500000.0,
          'credit_actuel': 325000.0,
          'taux_global': 35.0,
          'annee': annee ?? '2025',
        },
        {
          'id': 2,
          'num_compte': '6562',
          'nom_compte': 'Frais de transport',
          'credit_initial': 650000.0,
          'credit_actuel': 520000.0,
          'taux_global': 20.0,
          'annee': annee ?? '2025',
        },
        {
          'id': 3,
          'num_compte': '6563',
          'nom_compte': 'Frais de restauration',
          'credit_initial': 450000.0,
          'credit_actuel': 450000.0,
          'taux_global': 0.0,
          'annee': annee ?? '2025',
        },
        {
          'id': 4,
          'num_compte': '6564',
          'nom_compte': 'Frais de formation',
          'credit_initial': 380000.0,
          'credit_actuel': 350000.0,
          'taux_global': 8.0,
          'annee': annee ?? '2025',
        },
        {
          'id': 5,
          'num_compte': '6565',
          'nom_compte': "Frais d'infrastructure",
          'credit_initial': 750000.0,
          'credit_actuel': 560000.0,
          'taux_global': 25.0,
          'annee': annee ?? '2025',
        },
      ];
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors du chargement des comptes: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Methode pour charger les statistiques
  Future<void> loadStats() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      
      _stats = {
        'total_comptes': _comptes.length,
        'total_credit_initial': _comptes.fold(0.0, (sum, c) => sum + (c['credit_initial'] ?? 0.0)),
        'total_credit_actuel': _comptes.fold(0.0, (sum, c) => sum + (c['credit_actuel'] ?? 0.0)),
        'taux_moyen': _comptes.isEmpty ? 0.0 : _comptes.fold(0.0, (sum, c) => sum + (c['taux_global'] ?? 0.0)) / _comptes.length,
      };
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des stats: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Methode pour creer un compte
  Future<bool> createCompte(Map<String, dynamic> compteData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final newCompte = {
        'id': _comptes.length + 1,
        'num_compte': compteData['num_compte'],
        'nom_compte': compteData['nom_compte'],
        'credit_initial': compteData['credit_initial']?.toDouble() ?? 0.0,
        'credit_actuel': compteData['credit_actuel']?.toDouble() ?? 0.0,
        'taux_global': compteData['taux_global']?.toDouble() ?? 0.0,
        'annee': compteData['annee'] ?? '2025',
        'region': compteData['region'] ?? 'Haute Matsiatra',
      };
      
      _comptes.add(newCompte);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la creation: $e';
      notifyListeners();
      return false;
    }
  }

  // Methode pour mettre a jour un compte
  Future<bool> updateCompte(int id, Map<String, dynamic> compteData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final index = _comptes.indexWhere((c) => c['id'] == id);
      if (index == -1) {
        _isLoading = false;
        _errorMessage = 'Compte non trouve';
        notifyListeners();
        return false;
      }

      _comptes[index] = {
        ..._comptes[index],
        'nom_compte': compteData['nom_compte'] ?? _comptes[index]['nom_compte'],
        'credit_initial': compteData['credit_initial']?.toDouble() ?? _comptes[index]['credit_initial'],
        'credit_actuel': compteData['credit_actuel']?.toDouble() ?? _comptes[index]['credit_actuel'],
        'taux_global': compteData['taux_global']?.toDouble() ?? _comptes[index]['taux_global'],
      };
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la modification: $e';
      notifyListeners();
      return false;
    }
  }

  // Methode pour supprimer un compte
  Future<bool> deleteCompte(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final index = _comptes.indexWhere((c) => c['id'] == id);
      if (index == -1) {
        _isLoading = false;
        _errorMessage = 'Compte non trouve';
        notifyListeners();
        return false;
      }

      _comptes.removeAt(index);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la suppression: $e';
      notifyListeners();
      return false;
    }
  }

  // Methode pour obtenir un compte par son id
  Map<String, dynamic>? getCompteById(int id) {
    try {
      return _comptes.firstWhere((c) => c['id'] == id);
    } catch (e) {
      return null;
    }
  }

  // Methode pour vider la liste
  void clearComptes() {
    _comptes.clear();
    _stats = null;
    notifyListeners();
  }

  // Methode pour reinitialiser les erreurs
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}