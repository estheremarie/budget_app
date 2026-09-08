// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  // ============================================================
  // GETTERS
  // ============================================================
  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  // ✅ GETTER pour le nom d'affichage
  String get displayName {
    if (_user != null) {
      if (_user!.prenom != null && _user!.prenom!.isNotEmpty) {
        return _user!.prenom!;
      }
      return _user!.nom;
    }
    return 'Utilisateur';
  }

  // ✅ GETTER pour le nom complet
  String get fullName {
    if (_user != null) {
      return _user!.fullName;
    }
    return 'Utilisateur';
  }

  // ============================================================
  // SETTERS
  // ============================================================
  void setToken(String token) {
    _token = token;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ============================================================
  // LOGIN - Connexion avec 'nom'
  // ============================================================
  Future<bool> login(String nom, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // ✅ URL correcte pour le login
      final url = Uri.parse('${ApiConfig.authUrl}/login');
      print('═══════════════════════════════════════════════════════════════');
      print('🔐 TENTATIVE DE CONNEXION');
      print('═══════════════════════════════════════════════════════════════');
      print('👤 Nom: $nom');
      print('🌐 URL: $url');

      final response = await http.post(
        url,
        headers: ApiConfig.getHeadersWithoutToken(),
        body: json.encode({
          'nom': nom,
          'password': password,
        }),
      );

      print('📥 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Réponse: $data');

        if (data['success'] == true) {
          _token = data['token'];
          _user = UserModel.fromJson(data['user'] ?? {});
          _isLoading = false;
          _errorMessage = null;
          notifyListeners();
          print('✅ Connexion réussie !');
          print('✅ Token: ${_token?.substring(0, 30)}...');
          print('✅ Utilisateur: ${_user?.fullName}');
          print('✅ Prénom: ${_user?.prenom}');
          print('✅ Nom: ${_user?.nom}');
          print('✅ Email: ${_user?.email}');
          print('✅ Rôle: ${_user?.role}');
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Identifiants incorrects';
          _isLoading = false;
          notifyListeners();
          print('❌ Erreur: $_errorMessage');
          return false;
        }
      } else if (response.statusCode == 401) {
        _errorMessage = 'Identifiants incorrects';
        _isLoading = false;
        notifyListeners();
        print('❌ Erreur 401: $_errorMessage');
        return false;
      } else {
        try {
          final data = json.decode(response.body);
          _errorMessage = data['message'] ?? 'Erreur de connexion';
        } catch (e) {
          _errorMessage = 'Erreur de connexion (${response.statusCode})';
        }
        _isLoading = false;
        notifyListeners();
        print('❌ Erreur ${response.statusCode}: $_errorMessage');
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur de connexion au serveur: $e';
      _isLoading = false;
      notifyListeners();
      print('❌ Erreur login: $e');
      return false;
    }
  }

  // ============================================================
  // SEND RECOVERY CODE - Envoi du code à 6 chiffres
  // ============================================================
  Future<bool> sendRecoveryCode(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse('${ApiConfig.authUrl}/send-recovery-code');
      print('═══════════════════════════════════════════════════════════════');
      print('📨 ENVOI DU CODE DE RÉCUPÉRATION');
      print('═══════════════════════════════════════════════════════════════');
      print('📧 Email: $email');
      print('🌐 URL: $url');

      final response = await http.post(
        url,
        headers: ApiConfig.getHeadersWithoutToken(),
        body: json.encode({'email': email}),
      );

      print('📥 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          _errorMessage = null;
          notifyListeners();
          print('✅ Code envoyé avec succès');
          print('📦 Code: ${data['data']?['code']}');
          print('👤 Utilisateur: ${data['data']?['user']?['nom']}');
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de l\'envoi du code';
          _isLoading = false;
          notifyListeners();
          print('❌ Erreur: $_errorMessage');
          return false;
        }
      } else if (response.statusCode == 404) {
        _errorMessage = 'Aucun utilisateur trouvé avec cet email';
        _isLoading = false;
        notifyListeners();
        print('❌ Erreur 404: $_errorMessage');
        return false;
      } else {
        try {
          final data = json.decode(response.body);
          _errorMessage = data['message'] ?? 'Erreur lors de l\'envoi du code';
        } catch (e) {
          _errorMessage = 'Erreur lors de l\'envoi du code (${response.statusCode})';
        }
        _isLoading = false;
        notifyListeners();
        print('❌ Erreur ${response.statusCode}: $_errorMessage');
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      print('❌ Erreur sendRecoveryCode: $e');
      return false;
    }
  }

  // ============================================================
  // RESET PASSWORD WITH CODE - Réinitialisation avec code
  // ============================================================
  Future<bool> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse('${ApiConfig.authUrl}/reset-with-code');
      print('═══════════════════════════════════════════════════════════════');
      print('🔄 RÉINITIALISATION AVEC CODE');
      print('═══════════════════════════════════════════════════════════════');
      print('📧 Email: $email');
      print('🔢 Code: $code');
      print('🌐 URL: $url');

      final response = await http.post(
        url,
        headers: ApiConfig.getHeadersWithoutToken(),
        body: json.encode({
          'email': email,
          'code': code,
          'newPassword': newPassword,
        }),
      );

      print('📥 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          _errorMessage = null;
          notifyListeners();
          print('✅ Mot de passe réinitialisé avec succès !');
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de la réinitialisation';
          _isLoading = false;
          notifyListeners();
          print('❌ Erreur: $_errorMessage');
          return false;
        }
      } else if (response.statusCode == 400) {
        try {
          final data = json.decode(response.body);
          _errorMessage = data['message'] ?? 'Code invalide ou expiré';
        } catch (e) {
          _errorMessage = 'Code invalide ou expiré';
        }
        _isLoading = false;
        notifyListeners();
        print('❌ Erreur 400: $_errorMessage');
        return false;
      } else {
        try {
          final data = json.decode(response.body);
          _errorMessage = data['message'] ?? 'Erreur lors de la réinitialisation';
        } catch (e) {
          _errorMessage = 'Erreur lors de la réinitialisation (${response.statusCode})';
        }
        _isLoading = false;
        notifyListeners();
        print('❌ Erreur ${response.statusCode}: $_errorMessage');
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      print('❌ Erreur resetPasswordWithCode: $e');
      return false;
    }
  }

  // ============================================================
  // RESET PASSWORD (avec token) - Ancienne méthode
  // ============================================================
  Future<bool> resetPassword(String token, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse('${ApiConfig.authUrl}/reset-password');
      print('═══════════════════════════════════════════════════════════════');
      print('🔄 RÉINITIALISATION AVEC TOKEN');
      print('═══════════════════════════════════════════════════════════════');
      print('🌐 URL: $url');

      final response = await http.post(
        url,
        headers: ApiConfig.getHeadersWithoutToken(),
        body: json.encode({
          'token': token,
          'newPassword': newPassword,
        }),
      );

      print('📥 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          _errorMessage = null;
          notifyListeners();
          print('✅ Mot de passe réinitialisé avec succès !');
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de la réinitialisation';
          _isLoading = false;
          notifyListeners();
          print('❌ Erreur: $_errorMessage');
          return false;
        }
      } else {
        try {
          final data = json.decode(response.body);
          _errorMessage = data['message'] ?? 'Erreur lors de la réinitialisation';
        } catch (e) {
          _errorMessage = 'Erreur lors de la réinitialisation (${response.statusCode})';
        }
        _isLoading = false;
        notifyListeners();
        print('❌ Erreur ${response.statusCode}: $_errorMessage');
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      print('❌ Erreur resetPassword: $e');
      return false;
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================
  Future<void> logout() async {
    _user = null;
    _token = null;
    _errorMessage = null;
    notifyListeners();
    print('👋 Déconnexion réussie');
  }

  // ============================================================
  // GET TOKEN
  // ============================================================
  String? getToken() {
    return _token;
  }

  // ============================================================
  // CHECK AUTH
  // ============================================================
  Future<bool> checkAuth() async {
    if (_token == null || _token!.isEmpty) {
      return false;
    }
    return true;
  }
}