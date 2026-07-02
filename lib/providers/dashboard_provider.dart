import 'package:flutter/material.dart';

class DashboardProvider extends ChangeNotifier {
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));
      _dashboardData = {
        'budget': {
          'total': 1234567.89,
          'consomme': 876543.21,
          'taux': 71.0,
        },
        'transactions': {
          'total': 45,
          'montantTotal': 1234567.89,
        },
        'alertes': [
          {'message': 'Crédit proche de l\'épuisement', 'type': 'warning'},
          {'message': 'Retard d\'ordonnancement', 'type': 'danger'},
        ],
      };
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}