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

  List<Map<String, dynamic>> get comptes => _comptes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get stats => _stats;
  Map<String, dynamic>? get regulations => _regulations;
  Map<String, dynamic>? get creditsAnnules => _creditsAnnules;

  // ============================================================
  // INITIALISATION
  // ============================================================

  // Initialiser le provider avec le contexte
  void init(BuildContext context) {
    // Récupérer le token depuis AuthProvider
    final authProvider = context.read<AuthProvider>();
    _token = authProvider.token;
    notifyListeners();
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
      print('📡 Comptes API Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _comptes = List<Map<String, dynamic>>.from(data['data']);
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors du chargement';
        }
      } else if (response.statusCode == 401) {
        _errorMessage = 'Session expirée, veuillez vous reconnecter';
      } else {
        _errorMessage = 'Erreur ${response.statusCode}: ${response.body}';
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
          await loadRegulations(numCompte, annee); // Recharger les régulations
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
          await loadComptes(); // Recharger la liste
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
          await loadComptes(); // Recharger la liste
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
  // MÉTHODES UTILITAIRES
  // ============================================================

  // Récupérer le token (public)
  Future<String?> _getToken() async {
    // Si le token est déjà stocké, le retourner
    if (_token != null && _token!.isNotEmpty) {
      return _token;
    }
    // Sinon, essayer de le récupérer depuis AuthProvider via le contexte
    // Note: Cette méthode doit être appelée avec un contexte valide
    return null;
  }

  // Mettre à jour le token (appelé par AuthProvider après login)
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
    notifyListeners();
  }

  // Réinitialiser les erreurs
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ============================================================
  // MÉTHODES DE RECHERCHE (avec données locales)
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
    return _comptes.fold(0.0, (sum, c) => sum + (c['credit_initial'] ?? 0.0));
  }

  // Obtenir le crédit actuel total
  double get totalCreditActuel {
    return _comptes.fold(0.0, (sum, c) => sum + (c['credit_actuel'] ?? 0.0));
  }

  // Obtenir la consommation totale
  double get totalConsomme {
    return _comptes.fold(0.0, (sum, c) => sum + (c['credit_consomme'] ?? 0.0));
  }

  // Obtenir le taux moyen
  double get tauxMoyen {
    if (_comptes.isEmpty) return 0.0;
    final total = _comptes.fold(0.0, (sum, c) => sum + (c['taux_global'] ?? 0.0));
    return total / _comptes.length;
  }
}