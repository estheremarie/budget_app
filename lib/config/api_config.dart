// lib/config/api_config.dart
import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  // ✅ IP de votre ordinateur
  static const String LOCAL_IP = '192.168.88.32';
  
  // URLs de base
  static const String baseUrlDev = 'http://192.168.88.32:3000/api';  // ✅ Utiliser l'IP, pas localhost
  static const String baseUrlEmulator = 'http://10.0.2.2:3000/api';
  static const String baseUrlPhysical = 'http://192.168.88.32:3000/api';

  static String get baseUrl {
    if (kIsWeb) {
      return baseUrlDev;  // ✅ Web (Chrome)
    } else if (Platform.isAndroid) {
      return baseUrlPhysical;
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
}