import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/portfolio_model.dart';

/// Provider for managing portfolio summary data, loading state, and errors.
class PortfolioProvider with ChangeNotifier {
  // --- Service dependency ---

  final ApiService _apiService = ApiService();

  // --- State fields ---

  PortfolioData? _portfolioData;
  bool _isLoading = false;
  String? _error;

  // --- Public getters for state ---

  PortfolioData? get portfolioData => _portfolioData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Loads the user's portfolio summary from the API.
  ///
  /// Updates loading and error state, parses data, and notifies listeners.
  Future<void> loadPortfolioData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _apiService.getPortfolioData();
      _portfolioData = PortfolioData.fromJson(data);
    } catch (e) {
      _error = e.toString();
      _portfolioData = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
