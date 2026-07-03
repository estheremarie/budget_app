// lib/config/api_config.dart
import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  // ✅ IP de votre ordinateur (trouvée avec ipconfig)
  static const String LOCAL_IP = '192.168.88.16';  // 👈 Changer ici si besoin
  
  // URLs de base
  static const String baseUrlDev = 'http://localhost:3000/api';           // Web (Chrome)
  static const String baseUrlEmulator = 'http://10.0.2.2:3000/api';      // Android Emulator
  static const String baseUrlPhysical = 'http://$LOCAL_IP:3000/api';     // Téléphone physique

  // ✅ URLs spécifiques
  static String get baseUrl {
    if (kIsWeb) {
      return baseUrlDev;  // ✅ Web (Chrome)
    } else if (Platform.isAndroid) {
      // Vérifier si c'est un émulateur
      return baseUrlPhysical;  // 👈 Changer pour le test
    } else if (Platform.isIOS) {
      return baseUrlDev;
    } else {
      return baseUrlDev;
    }
  }

  // ✅ URLs des endpoints
  static String get authUrl => '$baseUrl/auth';
  static String get comptesUrl => '$baseUrl/comptes';
  static String get transactionsUrl => '$baseUrl/transactions';
  static String get dashboardUrl => '$baseUrl/dashboard';
  static String get regulationsUrl => '$baseUrl/comptes/regulations';
  static String get creditsAnnulesUrl => '$baseUrl/comptes/credits-annuels';
  static String get demandesUrl => '$baseUrl/transactions/demandes';
  static String get notificationsUrl => '$baseUrl/transactions/notifications';

  // ✅ Méthode utilitaire pour les headers
  static Map<String, String> getHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ✅ Méthode utilitaire pour les headers sans token
  static Map<String, String> getHeadersWithoutToken() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  // ✅ Méthode pour obtenir l'URL complète d'un endpoint
  static String getUrl(String endpoint) {
    return '$baseUrl/$endpoint';
  }
}