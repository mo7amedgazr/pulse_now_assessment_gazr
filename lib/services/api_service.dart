import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../utils/errors.dart';

class ApiService {
  static const String baseUrl = AppConstants.baseUrl;
  
  Future<List<Map<String, dynamic>>> getMarketData() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/market-data'));
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        // Validate response structure
        if (jsonData is! Map<String, dynamic> || jsonData['data'] is! List) {
          throw DataFormatException('Malformed market data response');
        }

        // Validate each item in the data list
        final List rawList = jsonData['data'];
        for (final item in rawList) {
          if (item is! Map<String, dynamic> || !item.containsKey('symbol')) {
            throw DataFormatException('Invalid market data entry');
          }
        }

        return List<Map<String, dynamic>>.from(
            rawList.map((e) => Map<String, dynamic>.from(e)));
      } else if (response.statusCode >= 500) {
        throw NetworkException('Server error: ${response.statusCode}');
      } else {
        throw ApiException('Failed to load market data: ${response.statusCode}');
      }
    } on DataFormatException catch (e) {
      // Rethrow known data format errors
      throw e;
    } on ApiException catch (e) {
      throw e;
    } on NetworkException catch (e) {
      throw e;
    } catch (e) {
      // Unknown error
      throw ApiException('Error fetching market data: $e');
    }
  }

  /// Fetches the user's portfolio data from the backend.
  Future<Map<String, dynamic>> getPortfolioData() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/portfolio'));
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        // Validate response structure
        if (jsonData is! Map<String, dynamic> ||
            jsonData['data'] is! Map<String, dynamic>) {
          throw DataFormatException('Malformed portfolio data response');
        }

        final Map<String, dynamic> data = jsonData['data'];
        // Validate required fields
        if (!data.containsKey('totalValue') ||
            !data.containsKey('totalPnl') ||
            !data.containsKey('totalPnlPercent') ||
            !data.containsKey('totalHoldings') ||
            !data.containsKey('lastUpdated')) {
          throw DataFormatException('Missing fields in portfolio data');
        }

        return data;
      } else if (response.statusCode >= 500) {
        throw NetworkException('Server error: ${response.statusCode}');
      } else {
        throw ApiException('Failed to load portfolio data: ${response.statusCode}');
      }
    } on DataFormatException catch (e) {
      throw e;
    } on ApiException catch (e) {
      throw e;
    } on NetworkException catch (e) {
      throw e;
    } catch (e) {
      throw ApiException('Error fetching portfolio data: $e');
    }
  }

  // Logs an analytics event to the backend
  Future<void> logAnalyticsEvent(String name, Map<String, dynamic> params) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/analytics/event'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'event': name,
          'params': params,
        }),
      );
      if (response.statusCode != 200) {
        throw ApiException('Failed to log analytics event: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Error logging analytics event: $e');
    }
  }
}
