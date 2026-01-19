import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class AnalyticsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  Map<String, dynamic>? _overview;
  Map<String, dynamic>? _trends;
  Map<String, dynamic>? _sentiment;
  bool _isLoading = false;
  String? _error;
  
  Map<String, dynamic>? get overview => _overview;
  Map<String, dynamic>? get trends => _trends;
  Map<String, dynamic>? get sentiment => _sentiment;
  bool get isLoading => _isLoading;
  String? get error => _error;

  
  Future<void> loadOverview() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // TODO: Implement API call
      // final response = await _apiService.getAnalyticsOverview();
      // _overview = response['data'];
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logEvent(String event, Map<String, dynamic> params) async {
    try {
      await _apiService.logAnalyticsEvent(event, params);
    } catch (e) {
      // Optionally, set _error or handle analytics logging errors
      if (kDebugMode) {
        print('Analytics logging failed: $e');
      }
    }
  }
}
