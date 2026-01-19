// Portfolio summary data model

class PortfolioData {
  final double totalValue;
  final double totalPnl;
  final double totalPnlPercent;
  final int totalHoldings;
  final DateTime lastUpdated;

  PortfolioData({
    required this.totalValue,
    required this.totalPnl,
    required this.totalPnlPercent,
    required this.totalHoldings,
    required this.lastUpdated,
  });

  factory PortfolioData.fromJson(Map<String, dynamic> json) {
    return PortfolioData(
      totalValue: double.tryParse(json['totalValue'].toString()) ?? 0.0,
      totalPnl: double.tryParse(json['totalPnl'].toString()) ?? 0.0,
      totalPnlPercent: double.tryParse(json['totalPnlPercent'].toString()) ?? 0.0,
      totalHoldings: int.tryParse(json['totalHoldings'].toString()) ?? 0,
      lastUpdated: DateTime.tryParse(json['lastUpdated'].toString()) ?? DateTime.now(),
    );
  }
}
