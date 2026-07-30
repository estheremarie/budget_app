import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ✅ Configuration des URLs selon l'environnement
  static const String _baseUrlDev = 'http://localhost:3000/api';
  static const String _baseUrlEmulator = 'http://10.0.2.2:3000/api';
  static const String _baseUrlPhysical = 'http://10.32.108.174:3000/api';
  
  static String get baseUrl {
    if (kIsWeb) { 
      return _baseUrlDev;
    } else if (Platform.isAndroid) {
      return _baseUrlPhysical;
    } else if (Platform.isIOS) {
      return _baseUrlPhysical;
    } else {
      return _baseUrlDev;
    }
  }
  
  String? _token;

  // ✅ Vérifier que le token n'est pas null
  Map<String, String> get _headers {
    final token = _token;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // =====================================================
  // STOCKAGE DU TOKEN
  // =====================================================
  
  Future<void> _saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      _token = token;
      print('✅ Token sauvegardé');
    } catch (e) {
      print('❌ Erreur sauvegarde token: $e');
    }
  }

  Future<void> _loadToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
      if (_token == null || _token!.isEmpty) {
        _token = null;
      }
    } catch (e) {
      print('❌ Erreur chargement token: $e');
      _token = null;
    }
  }

  Future<void> _clearToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      _token = null;
      print('✅ Token effacé');
    } catch (e) {
      print('❌ Erreur effacement token: $e');
    }
  }

  // =====================================================
  // AUTH
  // =====================================================
  
  Future<Map<String, dynamic>> login(String username, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');
    print('🔍 Connexion à: $url');
    
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      print('📥 Status: ${response.statusCode}');
      final data = jsonDecode(response.body);
      print('📦 Réponse: $data');
      
      if (response.statusCode == 200 && data['success'] == true) {
        String? token;
        
        if (data['token'] != null && data['token'] is String && data['token'].isNotEmpty) {
          token = data['token'];
        } else if (data['data'] != null && data['data']['token'] != null && data['data']['token'].isNotEmpty) {
          token = data['data']['token'];
        }
        
        if (token != null && token.isNotEmpty) {
          await _saveToken(token);
          print('✅ Token reçu: ${token.substring(0, 20)}...');
          
          final userData = data['user'] ?? data['data']?['user'];
          
          if (userData != null) {
            return {
              'user': userData,
              'token': token,
            };
          } else {
            return {
              'user': {
                'id': 0,
                'username': username,
                'nom': '',
                'prenom': '',
                'role': 'Utilisateur',
                'email': '',
              },
              'token': token,
            };
          }
        } else {
          print('❌ Token non trouvé dans la réponse');
          print('📦 Structure reçue: ${data.keys}');
          throw Exception('Token non reçu du serveur');
        }
      } else {
        throw Exception(data['message'] ?? 'Erreur de connexion');
      }
    } catch (e) {
      print('❌ Erreur login: $e');
      rethrow;
    }
  }

  // =====================================================
  // ✅ NOUVEAU : Envoyer un code de récupération
  // =====================================================
  Future<Map<String, dynamic>> sendRecoveryCode(String email) async {
    final url = Uri.parse('$baseUrl/auth/send-recovery-code');
    print('🔍 Envoi du code à: $email');
    
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
      }),
    );

    final data = jsonDecode(response.body);
    
    if (response.statusCode == 200 && data['success'] == true) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur lors de l\'envoi du code');
    }
  }

  // =====================================================
  // ✅ NOUVEAU : Réinitialiser avec code
  // =====================================================
  Future<Map<String, dynamic>> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final url = Uri.parse('$baseUrl/auth/reset-with-code');
    print('🔍 Réinitialisation avec code');
    
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'code': code,
        'newPassword': newPassword,
      }),
    );

    final data = jsonDecode(response.body);
    
    if (response.statusCode == 200 && data['success'] == true) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Code invalide ou expiré');
    }
  }

  // =====================================================
  // ANCIENNES MÉTHODES (conservées pour compatibilité)
  // =====================================================
  
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final url = Uri.parse('$baseUrl/auth/forgot-password');
    print('🔍 Envoi de l\'email à: $url');
    
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
      }),
    );

    final data = jsonDecode(response.body);
    
    if (response.statusCode == 200 && data['success'] == true) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur lors de l\'envoi de l\'email');
    }
  }

  Future<Map<String, dynamic>> resetPassword(String token, String newPassword) async {
    final url = Uri.parse('$baseUrl/auth/reset-password');
    print('🔍 Réinitialisation du mot de passe');
    
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'token': token,
        'newPassword': newPassword,
      }),
    );

    final data = jsonDecode(response.body);
    
    if (response.statusCode == 200 && data['success'] == true) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur lors de la réinitialisation');
    }
  }

  Future<void> logout() async {
    await _clearToken();
  }

  Future<String?> getToken() async {
    if (_token == null || _token!.isEmpty) {
      await _loadToken();
    }
    return _token;
  }

  // =====================================================
  // DASHBOARD
  // =====================================================
  
  Future<Map<String, dynamic>> getDashboard() async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw Exception('Non authentifié');
    
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard'),
      headers: _headers,
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Erreur lors du chargement du dashboard');
    }
  }

  // =====================================================
  // COMPTES
  // =====================================================
  
  Future<List<dynamic>> getComptes({String? annee, String? region}) async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw Exception('Non authentifié');
    
    String url = '$baseUrl/comptes';
    final params = [];
    if (annee != null) params.add('annee=$annee');
    if (region != null) params.add('region=$region');
    if (params.isNotEmpty) url += '?${params.join('&')}';
    
    final response = await http.get(
      Uri.parse(url),
      headers: _headers,
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Erreur lors du chargement des comptes');
    }
  }

  Future<Map<String, dynamic>> createCompte(Map<String, dynamic> data) async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw Exception('Non authentifié');
    
    final response = await http.post(
      Uri.parse('$baseUrl/comptes'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final responseData = jsonDecode(response.body);
    if (response.statusCode == 201 && responseData['success'] == true) {
      return responseData['data'];
    } else {
      throw Exception(responseData['message'] ?? 'Erreur lors de la création');
    }
  }

  Future<Map<String, dynamic>> updateCompte(int id, Map<String, dynamic> data) async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw Exception('Non authentifié');
    
    final response = await http.put(
      Uri.parse('$baseUrl/comptes/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );
    final responseData = jsonDecode(response.body);
    if (response.statusCode == 200 && responseData['success'] == true) {
      return responseData['data'];
    } else {
      throw Exception(responseData['message'] ?? 'Erreur lors de la modification');
    }
  }

  Future<void> deleteCompte(int id) async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw Exception('Non authentifié');
    
    final response = await http.delete(
      Uri.parse('$baseUrl/comptes/$id'),
      headers: _headers,
    );
    final data = jsonDecode(response.body);
    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Erreur lors de la suppression');
    }
  }

  Future<Map<String, dynamic>> getComptesStats() async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw Exception('Non authentifié');
    
    final response = await http.get(
      Uri.parse('$baseUrl/comptes/stats'),
      headers: _headers,
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Erreur lors du chargement des statistiques');
    }
  }

  Future<List<dynamic>> getComptesRegionStats() async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw Exception('Non authentifié');
    
    final response = await http.get(
      Uri.parse('$baseUrl/comptes/region-stats'),
      headers: _headers,
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Erreur lors du chargement des statistiques par région');
    }
  }

  // =====================================================
  // TRANSACTIONS
  // =====================================================
  
  Future<List<dynamic>> getTransactions({
    String? statut,
    String? chapitre,
    String? annee,
    String? compte_id,
  }) async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw Exception('Non authentifié');
    
    String url = '$baseUrl/transactions';
    final params = [];
    if (statut != null && statut != 'Tous') params.add('statut=$statut');
    if (chapitre != null) params.add('chapitre=$chapitre');
    if (annee != null) params.add('annee=$annee');
    if (compte_id != null) params.add('compte_id=$compte_id');
    if (params.isNotEmpty) url += '?${params.join('&')}';
    
    final response = await http.get(
      Uri.parse(url),
      headers: _headers,
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Erreur lors du chargement des transactions');
    }
  }

  Future<Map<String, dynamic>> getTransactionsSummary() async {
    final token = await getToken();
    if (token == null || token.isEmpty) throw Exception('Non authentifié');
    
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/summary'),
      headers: _headers,
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Erreur lors du chargement du résumé');
    }
  }
}