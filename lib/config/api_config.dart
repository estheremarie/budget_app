import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  // ✅ IP de votre ordinateur (trouvée avec ipconfig)
  static const String LOCAL_IP = '192.168.1.45';  // 👈 Changer ici
  
  static const String baseUrlDev = 'http://localhost:3000/api';           // Chrome
  static const String baseUrlEmulator = 'http://10.0.2.2:3000/api';      // Android Emulator
  static const String baseUrlPhysical = 'http://$LOCAL_IP:3000/api';     // Téléphone physique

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
}