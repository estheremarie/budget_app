// lib/config/api_config.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiConfig {
  // ✅ IP actuelle du serveur
  static const String LOCAL_IP = '192.168.88.14';
  static const String PORT = '3000';
  
  // URLs de base
  static const String baseUrlDev = 'http://$LOCAL_IP:$PORT/api';
  static const String baseUrlEmulator = 'http://10.0.2.2:$PORT/api';
  static const String baseUrlPhysical = 'http://$LOCAL_IP:$PORT/api';
  static const String baseUrlWeb = 'http://$LOCAL_IP:$PORT/api';

  static String get baseUrl {
    if (kIsWeb) {
      return baseUrlWeb;
    } else if (Platform.isAndroid) {
      return baseUrlEmulator;
    } else if (Platform.isIOS) {
      return baseUrlDev;
    } else {
      return baseUrlDev;
    }
  }

  // URLs des endpoints
  static String get authUrl => '$baseUrl/auth';
  static String get comptesUrl => '$baseUrl/comptes';
  static String get transactionsUrl => '$baseUrl/transactions';
  static String get dashboardUrl => '$baseUrl/dashboard';
  static String get regulationsUrl => '$baseUrl/comptes/regulations';
  static String get creditsAnnulesUrl => '$baseUrl/comptes/credits-annuels';
  static String get demandesUrl => '$baseUrl/transactions/demandes';
  static String get notificationsUrl => '$baseUrl/transactions/notifications';
  
  // ✅ URL pour créer une transaction (POST /api/transactions)
  static String get createTransactionUrl => '$baseUrl/transactions';

  // Headers pour les requêtes avec token
  static Map<String, String> getHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Headers pour les requêtes sans token
  static Map<String, String> getHeadersWithoutToken() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  // Méthode utilitaire pour construire une URL complète
  static String getUrl(String endpoint) {
    return '$baseUrl/$endpoint';
  }

  // ✅ Vérifier si le serveur est accessible
  static Future<bool> isServerAccessible() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/check'),
        headers: getHeadersWithoutToken(),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // ✅ Obtenir l'URL de base pour un environnement spécifique
  static String getBaseUrlForEnvironment() {
    if (kIsWeb) {
      return 'http://$LOCAL_IP:$PORT/api';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:$PORT/api';
    } else if (Platform.isIOS) {
      return 'http://$LOCAL_IP:$PORT/api';
    } else {
      return 'http://$LOCAL_IP:$PORT/api';
    }
  }
}