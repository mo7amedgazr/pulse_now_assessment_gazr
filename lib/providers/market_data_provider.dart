import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/market_data_model.dart';
import '../services/websocket_service.dart';
import '../utils/errors.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider for managing market data state, updates, error handling, and caching.
class MarketDataProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final WebSocketService _wsService = WebSocketService();

  final List<MarketData> _marketData = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _wsSubscription;

  List<MarketData> get marketData => _marketData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  MarketDataProvider() {
    // Connect to WebSocket for real-time updates.
    _wsService.connect();
    _wsSubscription = _wsService.stream?.listen(
      _onWebSocketUpdate,
      onError: _onWebSocketError,
    );
  }

  /// Handle incoming WebSocket updates and update the relevant market data.
  void _onWebSocketUpdate(Map<String, dynamic> json) {
    try {
      final update = MarketData.fromJson(json);
      final idx = _marketData.indexWhere((e) => e.symbol == update.symbol);
      if (idx >= 0) {
        _marketData[idx] = update;
        notifyListeners();
      }
    } catch (e) {
      // Handle/Log invalid updates if needed
    }
  }

  /// Handle WebSocket errors.
  void _onWebSocketError(dynamic error) {
    _error = error is AppException ? error.message : error.toString();
    notifyListeners();
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    _wsService.disconnect();
    super.dispose();
  }

  /// Load market data from the API, handle errors, support offline caching, and notify listeners.
  Future<void> loadMarketData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    const cacheKey = 'market_data_cache';

    try {
      final data = await _apiService.getMarketData();
      _marketData.clear();
      _marketData.addAll(data.map((json) => MarketData.fromJson(json)).toList());

      // Cache the latest good response as a JSON string
      await prefs.setString(cacheKey, jsonEncode(data));
    } on AppException catch (e) {
      _error = e.message;

      // On error, try to load from cache if available
      final cached = prefs.getString(cacheKey);
      if (cached != null) {
        try {
          final List decoded = jsonDecode(cached);
          _marketData.clear();
          _marketData.addAll(decoded.map((json) => MarketData.fromJson(json)).toList());
          _error = '${e.message} (showing cached data)';
        } catch (_) {
          // Ignore cache if corrupted
        }
      }
    } catch (e) {
      _error = 'Unknown error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
