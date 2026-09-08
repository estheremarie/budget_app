// lib/config/api_config.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiConfig {
  // ============================================================
  // CONFIGURATION DE L'API - IP DU SERVEUR
  // ============================================================
  
  // ✅ CORRECTION : Supprimer les espaces
  static const String LOCAL_IP = '10.152.105.174';  
  static const String PORT = '8080';
  
  // ============================================================
  // CONSTRUCTION DE L'URL DE BASE
  // ============================================================
  static String get baseUrl {
    if (kIsWeb) {
      // ✅ Pour le web, utiliser localhost
      return 'http://localhost:$PORT';
    }
    return 'http://$LOCAL_IP:$PORT';
  }

  // ============================================================
  // URLS DES ENDPOINTS - CORRIGÉES POUR LE SERVEUR
  // ============================================================
  
  // ✅ L'API base est maintenant sans /api pour correspondre au serveur
  // Le serveur utilise /auth, /comptes, etc.
  static String get apiBase => baseUrl;  // ← Changement ici !
  
  // ✅ Routes d'authentification
  static String get authUrl => '$baseUrl/auth';  // ← Changement ici !
  
  // ✅ Routes des comptes
  static String get comptesUrl => '$baseUrl/comptes';
  
  // ✅ Routes des transactions
  static String get transactionsUrl => '$baseUrl/transactions';
  
  // ✅ Routes du tableau de bord
  static String get dashboardUrl => '$baseUrl/dashboard';
  
  // ✅ Routes des régulations
  static String get regulationsUrl => '$baseUrl/comptes/regulations';
  
  // ✅ Routes des crédits annuels
  static String get creditsAnnulesUrl => '$baseUrl/comptes/credits-annuels';
  
  // ✅ Routes des demandes
  static String get demandesUrl => '$baseUrl/transactions/demandes';
  
  // ✅ Routes des notifications
  static String get notificationsUrl => '$baseUrl/transactions/notifications';
  
  // ✅ Route de création de transaction
  static String get createTransactionUrl => '$baseUrl/transactions';
  
  // ✅ Route de santé
  static String get healthUrl => '$baseUrl/health';

  // ============================================================
  // HEADERS
  // ============================================================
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

  // ============================================================
  // MÉTHODES UTILITAIRES
  // ============================================================
  static String getUrl(String endpoint) {
    return '$baseUrl/$endpoint';
  }

  static Future<bool> isServerAccessible() async {
    try {
      // ✅ Utiliser la route de santé correcte
      final response = await http.get(
        Uri.parse(healthUrl),
        headers: getHeadersWithoutToken(),
      );
      print('✅ Health check status: ${response.statusCode}');
      print('✅ Réponse: ${response.body}');
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Serveur inaccessible: $e');
      return false;
    }
  }

  static void printConfig() {
    print('═══════════════════════════════════════════════════════════════');
    print('📡 CONFIGURATION API');
    print('═══════════════════════════════════════════════════════════════');
    print('   Base URL    : $baseUrl');
    print('   Auth URL    : $authUrl');
    print('   Comptes URL : $comptesUrl');
    print('   Health URL  : $healthUrl');
    print('   IP          : ${kIsWeb ? "localhost" : LOCAL_IP}');
    print('   Port        : $PORT');
    print('   Platform    : ${kIsWeb ? "Web" : (Platform.isAndroid ? "Android" : Platform.isIOS ? "iOS" : "Desktop")}');
    print('═══════════════════════════════════════════════════════════════');
  }
}