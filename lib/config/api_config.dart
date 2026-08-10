// lib/config/api_config.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiConfig {
  
  // ✅ CORRECTION : Supprimer l'espace avant l'IP
  static const String LOCAL_IP = '192.168.88.43';  // ← Plus d'espace !
  static const String PORT = '3000';
  
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://$LOCAL_IP:$PORT/api';
    } else if (Platform.isAndroid) {
      return 'http://$LOCAL_IP:$PORT/api';
    } else if (Platform.isIOS) {
      return 'http://$LOCAL_IP:$PORT/api';
    } else {
      return 'http://$LOCAL_IP:$PORT/api';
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
  static String get createTransactionUrl => '$baseUrl/transactions';

  static Map<String, String> getHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, String> getHeadersWithoutToken() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  static String getUrl(String endpoint) {
    return '$baseUrl/$endpoint';
  }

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

  static String getBaseUrlForEnvironment() {
    return 'http://$LOCAL_IP:$PORT/api';
  }
}