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

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  void setToken(String token) {
    _token = token;
    notifyListeners();
  }

  // Connexion
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('═══════════════════════════════════════════════════════════════');
      print('🔐 TENTATIVE DE CONNEXION');
      print('═══════════════════════════════════════════════════════════════');
      print('👤 Username: $username');
      print('🔍 Connexion à: ${ApiConfig.authUrl}/login');

      final response = await http.post(
        Uri.parse('${ApiConfig.authUrl}/login'),
        headers: ApiConfig.getHeadersWithoutToken(),
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      print('📥 Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 Réponse: ${data}');

        if (data['success'] == true) {
          _token = data['token'];
          _user = UserModel.fromJson(data['user']);
          _isLoading = false;
          _errorMessage = null;
          notifyListeners();
          print('✅ Token sauvegardé');
          print('✅ Token reçu: ${_token?.substring(0, 30)}...');
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Identifiants incorrects';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        final data = json.decode(response.body);
        _errorMessage = data['message'] ?? 'Erreur de connexion';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      print('❌ Erreur login: $e');
      return false;
    }
  }

  // Envoyer un code de récupération
  Future<bool> sendRecoveryCode(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.authUrl}/send-recovery-code'),
        headers: ApiConfig.getHeadersWithoutToken(),
        body: json.encode({'email': email}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de l\'envoi du code';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Réinitialiser le mot de passe avec code
  Future<bool> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.authUrl}/reset-with-code'),
        headers: ApiConfig.getHeadersWithoutToken(),
        body: json.encode({
          'email': email,
          'code': code,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de la réinitialisation';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ AJOUT DE LA MÉTHODE resetPassword (pour la réinitialisation avec token)
  Future<bool> resetPassword(String token, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.authUrl}/reset-password'),
        headers: ApiConfig.getHeadersWithoutToken(),
        body: json.encode({
          'token': token,
          'newPassword': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Erreur lors de la réinitialisation';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = 'Erreur ${response.statusCode}';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Déconnexion
  Future<void> logout() async {
    _user = null;
    _token = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Récupérer le token pour les autres providers
  String? getToken() {
    return _token;
  }
}