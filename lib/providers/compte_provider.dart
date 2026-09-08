// lib/providers/compte_provider.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';

class CompteProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _comptes = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _stats;
  Map<String, dynamic>? _regulations;
  Map<String, dynamic>? _creditsAnnules;
  String? _token;

  // ============================================================
  // ANALYSE COMPARATIVE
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
  List<Map<String, dynamic>> get analyseComparative => _analyseComparative;
  Map<String, dynamic>? get analyseStats => _analyseStats;

  List<String> get comptesFormatted {
    return _comptes.map((compte) {
      final numCompte = compte['num_compte']?.toString() ?? 'N/A';
      final nomCompte = compte['nom_compte']?.toString() ?? 'Sans nom';
      return '$numCompte - $nomCompte';
    }).toList();
  }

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

  String getNomCompte(String numCompte) {
    final data = getCompteData(numCompte);
    return data?['nom_compte'] ?? 'Compte inconnu';
  }

  // ============================================================
  // MÉTHODES DE CHARGEMENT
  // ============================================================

  Future<void> loadComptes({String? annee}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _getToken();
      
      if (token == null || token.isEmpty) {
        print('⚠️ Aucun token, chargement des données de démonstration');
        _comptes = _getDemoComptes();
        _isLoading = false;
        notifyListeners();
        return;
      }

      print('🔑 Token présent, appel API...');
      final response = await http.get(
        Uri.parse('${ApiConfig.comptesUrl}?annee=${annee ?? '2026'}'),
        headers: ApiConfig.getHeaders(token),
      );

      print('📡 Comptes API Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _comptes = List<Map<String, dynamic>>.from(data['data'] ?? []).map((compte) {
            return {
              ...compte,
              'id': _toInt(compte['id']),
              'credit_initial': _toDouble(compte['credit_initial']),
              'credit_actuel': _toDouble(compte['credit_actuel']),
              'credit_consomme': _toDouble(compte['credit_consomme']),
              'taux_global': _toDouble(compte['taux_global']),
            };
          }).toList();
          print('✅ ${_comptes.length} comptes chargés depuis l\'API');
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement';
          _comptes = _getDemoComptes();
        }
      } else if (response.statusCode == 401) {
        _errorMessage = 'Session expirée, veuillez vous reconnecter';
        _comptes = _getDemoComptes();
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
        _comptes = _getDemoComptes();
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur: $e';
      print('❌ Erreur loadComptes: $e');
      _comptes = _getDemoComptes();
      notifyListeners();
    }
  }

  Future<void> loadStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        _stats = _calculateLocalStats();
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
          _stats = _calculateLocalStats();
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
        _stats = _calculateLocalStats();
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur lors du chargement des stats: $e';
      _stats = _calculateLocalStats();
      notifyListeners();
    }
  }

  Map<String, dynamic> _calculateLocalStats() {
    final totalComptes = _comptes.length;
    double totalCreditInitial = 0;
    double totalCreditActuel = 0;
    double totalConsomme = 0;
    double totalTaux = 0;
    
    for (var compte in _comptes) {
      totalCreditInitial += _toDouble(compte['credit_initial']);
      totalCreditActuel += _toDouble(compte['credit_actuel']);
      totalConsomme += _toDouble(compte['credit_consomme']);
      totalTaux += _toDouble(compte['taux_global']);
    }
    
    return {
      'total_comptes': totalComptes,
      'total_credit_initial': totalCreditInitial,
      'total_credit_actuel': totalCreditActuel,
      'total_credit_consomme': totalConsomme,
      'taux_moyen': totalComptes > 0 ? totalTaux / totalComptes : 0,
    };
  }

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
    }
  }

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
    }
  }

  // ============================================================
  // MÉTHODES DE CRÉATION
  // ============================================================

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
          await loadComptes();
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

      final Map<String, dynamic> updateData = {
        'nom_compte': compteData['nom_compte'] ?? '',
        'credit_initial': _toDouble(compteData['credit_initial'] ?? 0),
        'credit_actuel': _toDouble(compteData['credit_actuel'] ?? 0),
      };

      print('📝 Mise à jour compte ID $id: $updateData');

      final response = await http.put(
        Uri.parse('${ApiConfig.comptesUrl}/$id'),
        headers: ApiConfig.getHeaders(token),
        body: json.encode(updateData),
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
        final data = json.decode(response.body);
        _errorMessage = data['message'] ?? 'Erreur ${response.statusCode}';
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

      print('🗑️ Suppression compte ID $id');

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
        final data = json.decode(response.body);
        _errorMessage = data['message'] ?? 'Erreur ${response.statusCode}';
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
  // ✅ NOUVELLES MÉTHODES - ENGAGEMENTS ET LIQUIDATIONS
  // ============================================================

  // Récupérer les engagements d'un compte
  Future<List<Map<String, dynamic>>> getEngagements(String numCompte, {String? annee}) async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        return [];
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.comptesUrl}/$numCompte/engagements?annee=${annee ?? '2026'}'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data'] ?? []);
        }
      }
      return [];
    } catch (e) {
      print('❌ Erreur getEngagements: $e');
      return [];
    }
  }

  // Récupérer les liquidations d'un compte
  Future<List<Map<String, dynamic>>> getLiquidations(String numCompte, {String? annee}) async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        return [];
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.comptesUrl}/$numCompte/liquidations?annee=${annee ?? '2026'}'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data'] ?? []);
        }
      }
      return [];
    } catch (e) {
      print('❌ Erreur getLiquidations: $e');
      return [];
    }
  }

  // Récupérer le solde d'un compte
  Future<Map<String, dynamic>?> getSolde(String numCompte, {String? annee}) async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        return null;
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.comptesUrl}/$numCompte/solde?annee=${annee ?? '2026'}'),
        headers: ApiConfig.getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
      }
      return null;
    } catch (e) {
      print('❌ Erreur getSolde: $e');
      return null;
    }
  }

  // Créer un engagement
  Future<bool> createEngagement(String numCompte, double montant, {String? description, String? dateEngagement}) async {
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
        Uri.parse('${ApiConfig.comptesUrl}/$numCompte/engagements'),
        headers: ApiConfig.getHeaders(token),
        body: json.encode({
          'montant': montant,
          'description': description ?? '',
          'date_engagement': dateEngagement ?? DateTime.now().toIso8601String(),
          'annee': '2026',
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          notifyListeners();
          await loadComptes();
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

  // Créer une liquidation
  Future<bool> createLiquidation(String numCompte, double montant, {String? description, String? dateLiquidation}) async {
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
        Uri.parse('${ApiConfig.comptesUrl}/$numCompte/liquidations'),
        headers: ApiConfig.getHeaders(token),
        body: json.encode({
          'montant': montant,
          'description': description ?? '',
          'date_liquidation': dateLiquidation ?? DateTime.now().toIso8601String(),
          'annee': '2026',
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          notifyListeners();
          await loadComptes();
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

  // ============================================================
  // MÉTHODES UTILITAIRES
  // ============================================================

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(',', '.').trim();
      if (cleaned.isEmpty) return 0.0;
      try {
        return double.parse(cleaned);
      } catch (e) {
        return 0.0;
      }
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
      try {
        return double.parse(cleaned).toInt();
      } catch (e) {
        return 0;
      }
    }
    return 0;
  }

  Future<String?> _getToken() async {
    if (_token != null && _token!.isNotEmpty) {
      return _token;
    }
    return null;
  }

  void setToken(String token) {
    _token = token;
    print('✅ Token défini dans CompteProvider: ${token.substring(0, 30)}...');
    notifyListeners();
  }

  // ✅ Données de démonstration
  List<Map<String, dynamic>> _getDemoComptes() {
    return [
      {
        'id': 1,
        'num_compte': '6561',
        'nom_compte': 'Frais de soins médicaux',
        'credit_initial': 500000.0,
        'credit_actuel': 350000.0,
        'credit_consomme': 150000.0,
        'taux_global': 30.0,
        'region': 'Haute Matsiatra',
        'annee': '2026',
        'credit_annuel_initial': 500000.0,
        'credit_annuel_actuel': 350000.0,
      },
      {
        'id': 2,
        'num_compte': '6562',
        'nom_compte': 'Frais de transport',
        'credit_initial': 500000.0,
        'credit_actuel': 300000.0,
        'credit_consomme': 200000.0,
        'taux_global': 40.0,
        'region': 'Haute Matsiatra',
        'annee': '2026',
        'credit_annuel_initial': 500000.0,
        'credit_annuel_actuel': 300000.0,
      },
      {
        'id': 3,
        'num_compte': '6563',
        'nom_compte': 'Frais de restauration',
        'credit_initial': 500000.0,
        'credit_actuel': 450000.0,
        'credit_consomme': 50000.0,
        'taux_global': 10.0,
        'region': 'Haute Matsiatra',
        'annee': '2026',
        'credit_annuel_initial': 500000.0,
        'credit_annuel_actuel': 450000.0,
      },
    ];
  }

  // ============================================================
  // MÉTHODES DE RECHERCHE
  // ============================================================

  Map<String, dynamic>? getCompteById(int id) {
    try {
      return _comptes.firstWhere((c) => c['id'] == id);
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic>? getCompteByNum(String numCompte) {
    try {
      return _comptes.firstWhere((c) => c['num_compte'] == numCompte);
    } catch (e) {
      return null;
    }
  }

  void clearComptes() {
    _comptes.clear();
    _stats = null;
    _regulations = null;
    _creditsAnnules = null;
    _analyseComparative = [];
    _analyseStats = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  List<Map<String, dynamic>> getComptesByAnnee(String annee) {
    return _comptes.where((c) => c['annee'] == annee).toList();
  }

  List<Map<String, dynamic>> getComptesByRegion(String region) {
    return _comptes.where((c) => c['region'] == region).toList();
  }

  int get totalComptes => _comptes.length;

  double get totalCreditInitial {
    return _comptes.fold(0.0, (sum, c) => sum + _toDouble(c['credit_initial']));
  }

  double get totalCreditActuel {
    return _comptes.fold(0.0, (sum, c) => sum + _toDouble(c['credit_actuel']));
  }

  double get totalConsomme {
    return _comptes.fold(0.0, (sum, c) => sum + _toDouble(c['credit_consomme']));
  }

  double get tauxMoyen {
    if (_comptes.isEmpty) return 0.0;
    final total = _comptes.fold(0.0, (sum, c) => sum + _toDouble(c['taux_global']));
    return total / _comptes.length;
  }

  // ============================================================
  // ANALYSE COMPARATIVE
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