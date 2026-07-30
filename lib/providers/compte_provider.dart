// lib/providers/compte_provider.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';
import '../providers/auth_provider.dart';

class CompteProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _comptes = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _stats;
  Map<String, dynamic>? _regulations;
  Map<String, dynamic>? _creditsAnnules;
  String? _token;

  // ============================================================
  // ANALYSE COMPARATIVE - NOUVEAU
  // ============================================================
  List<Map<String, dynamic>> _analyseComparative = [];
  Map<String, dynamic>? _analyseStats;

  // ============================================================
  // GETTERS
  // ============================================================
  List<Map<String, dynamic>> get comptes => _comptes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get stats => _stats;
  Map<String, dynamic>? get regulations => _regulations;
  Map<String, dynamic>? get creditsAnnules => _creditsAnnules;

  // ✅ Nouveaux getters pour l'analyse comparative
  List<Map<String, dynamic>> get analyseComparative => _analyseComparative;
  Map<String, dynamic>? get analyseStats => _analyseStats;

  // GETTER pour obtenir la liste des comptes formatée (numéro + nom)
  List<String> get comptesFormatted {
    return _comptes.map((compte) {
      final numCompte = compte['num_compte']?.toString() ?? 'N/A';
      final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
      return '$numCompte - $nomCompte';
    }).toList();
  }

  // GETTER pour obtenir les données d'un compte par son numéro
  Map<String, dynamic>? getCompteData(String numCompte) {
    try {
      final compte = _comptes.firstWhere((c) => c['num_compte'] == numCompte);
      return {
        'num_compte': compte['num_compte']?.toString() ?? '',
        'nom_compte': compte['nom_compte']?.toString() ?? 'Sans nom',
        'credit_initial': _toDouble(compte['credit_initial']),
        'credit_actuel': _toDouble(compte['credit_actuel']),
        'taux': _toDouble(compte['taux_global'] ?? compte['taux']),
        'credit_consomme': _toDouble(compte['credit_consomme']),
        'region': compte['region']?.toString() ?? '',
        'annee': compte['annee']?.toString() ?? '',
      };
    } catch (e) {
      return null;
    }
  }

  // GETTER pour obtenir le nom d'un compte par son numéro
  String getNomCompte(String numCompte) {
    final data = getCompteData(numCompte);
    return data?['nom_compte'] ?? 'Compte inconnu';
  }

  // ============================================================
  // MÉTHODES DE CHARGEMENT
  // ============================================================

  // Charger les comptes depuis l'API
  Future<void> loadComptes({String? annee}) async {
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
        Uri.parse('${ApiConfig.comptesUrl}?annee=${annee ?? '2025'}'),
        headers: ApiConfig.getHeaders(token),
      );

      print('📡 Comptes API Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          // ✅ Convertir les données correctement
          _comptes = List<Map<String, dynamic>>.from(data['data']).map((compte) {
            return {
              ...compte,
              'id': _toInt(compte['id']),
              'credit_initial': _toDouble(compte['credit_initial']),
              'credit_actuel': _toDouble(compte['credit_actuel']),
              'credit_consomme': _toDouble(compte['credit_consomme']),
              'taux_global': _toDouble(compte['taux_global']),
              'credit_annuel_initial': _toDouble(compte['credit_annuel_initial']),
              'credit_annuel_actuel': _toDouble(compte['credit_annuel_actuel']),
            };
          }).toList();
          print('✅ ${_comptes.length} comptes chargés');
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement';
        }
      } else if (response.statusCode == 401) {
        _errorMessage = 'Session expirée, veuillez vous reconnecter';
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors du chargement des comptes: $e';
      print('❌ Erreur loadComptes: $e');
      notifyListeners();
      rethrow;
    }
  }

  // Charger les statistiques depuis l'API
  Future<void> loadStats() async {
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
        Uri.parse('${ApiConfig.comptesUrl}/stats'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _stats = data['data'];
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement des stats';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors du chargement des stats: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Charger les régulations d'un compte
  Future<void> loadRegulations(String numCompte, int annee) async {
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
        Uri.parse('${ApiConfig.regulationsUrl}?num_compte=$numCompte&annee=$annee'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _regulations = data['data'];
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement des régulations';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors du chargement des régulations: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Charger les crédits annuels
  Future<void> loadCreditsAnnules(String numCompte, int annee) async {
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
        Uri.parse('${ApiConfig.creditsAnnulesUrl}?num_compte=$numCompte&annee=$annee'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _creditsAnnules = data['data'];
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement des crédits';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors du chargement des crédits: $e';
      notifyListeners();
      rethrow;
    }
  }

  // ============================================================
  // MÉTHODES DE CRÉATION
  // ============================================================

  // Créer un compte
  Future<bool> createCompte(Map<String, dynamic> compteData) async {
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
        Uri.parse(ApiConfig.comptesUrl),
        headers: ApiConfig.getHeaders(token),
        body: json.encode(compteData),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          notifyListeners();
          await loadComptes(); // Recharger la liste
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de la création';
        }
      } else {
        final data = json.decode(response.body);
        _errorMessage = data['message'] ?? 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la création: $e';
      notifyListeners();
      return false;
    }
  }

  // Mettre à jour une régulation
  Future<bool> updateRegulation(String numCompte, int annee, int trimestre, double taux) async {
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
        Uri.parse(ApiConfig.regulationsUrl),
        headers: ApiConfig.getHeaders(token),
        body: json.encode({
          'num_compte': numCompte,
          'annee': annee,
          'trimestre': trimestre,
          'taux_regulation': taux,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          notifyListeners();
          await loadRegulations(numCompte, annee);
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de la mise à jour';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la mise à jour: $e';
      notifyListeners();
      return false;
    }
  }

  // ============================================================
  // MÉTHODES DE MISE À JOUR
  // ============================================================

  // Mettre à jour un compte
  Future<bool> updateCompte(int id, Map<String, dynamic> compteData) async {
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
        Uri.parse('${ApiConfig.comptesUrl}/$id'),
        headers: ApiConfig.getHeaders(token),
        body: json.encode(compteData),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          notifyListeners();
          await loadComptes();
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de la modification';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la modification: $e';
      notifyListeners();
      return false;
    }
  }

  // ============================================================
  // MÉTHODES DE SUPPRESSION
  // ============================================================

  // Supprimer un compte
  Future<bool> deleteCompte(int id) async {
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

      final response = await http.delete(
        Uri.parse('${ApiConfig.comptesUrl}/$id'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          notifyListeners();
          await loadComptes();
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de la suppression';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors de la suppression: $e';
      notifyListeners();
      return false;
    }
  }

  // ============================================================
  // MÉTHODES UTILITAIRES - CORRECTION ICI
  // ============================================================

  // ✅ Conversion sécurisée en double
  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      // Nettoyer la chaîne (remplacer virgule par point)
      final cleaned = value.replaceAll(',', '.').trim();
      // Si la chaîne est vide, retourner 0
      if (cleaned.isEmpty) return 0.0;
      try {
        return double.parse(cleaned);
      } catch (e) {
        print('⚠️ Erreur de conversion: "$value" -> 0.0');
        return 0.0;
      }
    }
    return 0.0;
  }

  // ✅ Conversion sécurisée en int
  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final cleaned = value.replaceAll(',', '.').trim();
      if (cleaned.isEmpty) return 0;
      try {
        return double.parse(cleaned).toInt();
      } catch (e) {
        return 0;
      }
    }
    return 0;
  }

  // Récupérer le token
  Future<String?> _getToken() async {
    if (_token != null && _token!.isNotEmpty) {
      return _token;
    }
    return null;
  }

  // Mettre à jour le token
  void setToken(String token) {
    _token = token;
    notifyListeners();
  }

  // Obtenir un compte par son ID
  Map<String, dynamic>? getCompteById(int id) {
    try {
      return _comptes.firstWhere((c) => c['id'] == id);
    } catch (e) {
      return null;
    }
  }

  // Obtenir un compte par son numéro
  Map<String, dynamic>? getCompteByNum(String numCompte) {
    try {
      return _comptes.firstWhere((c) => c['num_compte'] == numCompte);
    } catch (e) {
      return null;
    }
  }

  // Vider la liste des comptes
  void clearComptes() {
    _comptes.clear();
    _stats = null;
    _regulations = null;
    _creditsAnnules = null;
    _analyseComparative = [];
    _analyseStats = null;
    notifyListeners();
  }

  // Réinitialiser les erreurs
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ============================================================
  // MÉTHODES DE RECHERCHE
  // ============================================================

  // Filtrer les comptes par année
  List<Map<String, dynamic>> getComptesByAnnee(String annee) {
    return _comptes.where((c) => c['annee'] == annee).toList();
  }

  // Filtrer les comptes par région
  List<Map<String, dynamic>> getComptesByRegion(String region) {
    return _comptes.where((c) => c['region'] == region).toList();
  }

  // Obtenir le nombre total de comptes
  int get totalComptes => _comptes.length;

  // Obtenir le crédit total
  double get totalCreditInitial {
    return _comptes.fold(0.0, (sum, c) => sum + _toDouble(c['credit_initial']));
  }

  // Obtenir le crédit actuel total
  double get totalCreditActuel {
    return _comptes.fold(0.0, (sum, c) => sum + _toDouble(c['credit_actuel']));
  }

  // Obtenir la consommation totale
  double get totalConsomme {
    return _comptes.fold(0.0, (sum, c) => sum + _toDouble(c['credit_consomme']));
  }

  // Obtenir le taux moyen
  double get tauxMoyen {
    if (_comptes.isEmpty) return 0.0;
    final total = _comptes.fold(0.0, (sum, c) => sum + _toDouble(c['taux_global']));
    return total / _comptes.length;
  }

  // ============================================================
  // ✅ NOUVELLE MÉTHODE : Charger l'analyse comparative
  // ============================================================
  Future<void> loadAnalyseComparative({String? annee}) async {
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
        Uri.parse('${ApiConfig.comptesUrl}/analyse/comparative?annee=${annee ?? 2026}'),
        headers: ApiConfig.getHeaders(token),
      );

      print('📡 Analyse Comparative API Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _analyseComparative = List<Map<String, dynamic>>.from(data['data']['comptes'] ?? []);
          _analyseStats = Map<String, dynamic>.from(data['data']['stats'] ?? {});
          print('✅ ${_analyseComparative.length} comptes analysés');
          print('📊 Stats: ${_analyseStats}');
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement';
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur: $e';
      print('❌ Erreur loadAnalyseComparative: $e');
      notifyListeners();
    }
  }
}