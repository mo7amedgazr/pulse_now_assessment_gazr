import 'package:flutter_test/flutter_test.dart';
import 'package:pulsenow/models/portfolio_model.dart';

void main() {
  group('PortfolioData', () {
    /// Test that PortfolioData.fromJson correctly parses valid JSON input.
    test('fromJson parses valid data correctly', () {
      final json = {
        'totalValue': '12345.67',
        'totalPnl': '-123.45',
        'totalPnlPercent': '-1.23',
        'totalHoldings': '7',
        'lastUpdated': '2024-01-19T12:34:56.000Z',
      };
      final data = PortfolioData.fromJson(json);

      // Check that each field is parsed as expected.
      expect(data.totalValue, 12345.67);
      expect(data.totalPnl, -123.45);
      expect(data.totalPnlPercent, -1.23);
      expect(data.totalHoldings, 7);
      expect(data.lastUpdated, DateTime.parse('2024-01-19T12:34:56.000Z'));
    });

    /// Test that PortfolioData.fromJson handles missing or invalid fields safely.
    test('fromJson handles missing/invalid fields gracefully', () {
      final json = {
        // All fields missing or invalid
        'totalValue': null,
        'totalPnl': 'abc',
        // totalPnlPercent missing
        'totalHoldings': 'notAnInt',
        'lastUpdated': 'notADate',
      };
      final data = PortfolioData.fromJson(json);

      // Should return default values for invalid/missing fields.
      expect(data.totalValue, 0.0);
      expect(data.totalPnl, 0.0);
      expect(data.totalPnlPercent, 0.0);
      expect(data.totalHoldings, 0);
      // Allow a few seconds difference for "now"
      expect(data.lastUpdated.difference(DateTime.now()).inSeconds.abs() < 5, true);
    });

    /// Test that PortfolioData.fromJson works with numeric types as well as strings.
    test('fromJson parses int/double fields from numeric types', () {
      final json = {
        'totalValue': 1000,
        'totalPnl': 50.5,
        'totalPnlPercent': 5,
        'totalHoldings': 2,
        'lastUpdated': DateTime(2022, 5, 1, 10, 0, 0).toIso8601String(),
      };
      final data = PortfolioData.fromJson(json);

      expect(data.totalValue, 1000.0);
      expect(data.totalPnl, 50.5);
      expect(data.totalPnlPercent, 5.0);
      expect(data.totalHoldings, 2);
      expect(data.lastUpdated, DateTime(2022, 5, 1, 10, 0, 0));
    });
  });
}
