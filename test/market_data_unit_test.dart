import 'package:flutter_test/flutter_test.dart';
import 'package:pulsenow_flutter/models/market_data_model.dart';

void main() {
  group('MarketData.fromJson', () {
    test('parses valid JSON', () {
      final json = {
        'symbol': 'BTC/USD',
        'price': 45000.0,
        'change24h': 1000.0,
        'changePercent24h': 2.3,
      };
      final data = MarketData.fromJson(json);
      expect(data.symbol, 'BTC/USD');
      expect(data.price, 45000.0);
      expect(data.change24h, 1000.0);
      expect(data.changePercent24h, 2.3);
    });

    test('throws if required fields are missing', () {
      final json = {
        'symbol': 'BTC/USD',
        'price': 45000.0,
        // missing change24h, changePercent24h
      };
      expect(() => MarketData.fromJson(json), throwsA(isA<Exception>()));
    });

    test('throws if fields are wrong type', () {
      final json = {
        'symbol': 'BTC/USD',
        'price': 'not a number',
        'change24h': 1000.0,
        'changePercent24h': 2.3,
      };
      expect(() => MarketData.fromJson(json), throwsA(isA<Exception>()));
    });
  });
}
