import 'package:flutter/material.dart';
// ✅ Supprimer les imports incorrects
// import 'providers/auth_provider.dart';  // ❌ À SUPPRIMER
// import 'providers/compte_provider.dart';  // ❌ À SUPPRIMER
// import 'screens/login_screen.dart';  // ❌ À SUPPRIMER
// import 'screens/home_screen.dart';  // ❌ À SUPPRIMER
// import 'utils/constants.dart';  // ❌ À SUPPRIMER

class TransactionProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Simuler le chargement des transactions
  Future<void> loadTransactions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));
      _transactions = [
        {'id': 1, 'ref': 'TRX-001', 'montant': 150000, 'date': '2025-06-01', 'statut': 'Validé'},
        {'id': 2, 'ref': 'TRX-002', 'montant': 250000, 'date': '2025-06-02', 'statut': 'En attente'},
        {'id': 3, 'ref': 'TRX-003', 'montant': 350000, 'date': '2025-06-03', 'statut': 'Validé'},
      ];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTransaction(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}