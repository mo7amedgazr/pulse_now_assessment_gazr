class MarketData {
  final String symbol;
  final double price;
  final double change24h;
  final double changePercent24h;
  final double volume;

  const MarketData({
    required this.symbol,
    required this.price,
    required this.change24h,
    required this.changePercent24h,
    required this.volume,
  });

  factory MarketData.fromJson(Map<String, dynamic> json) {
    try {
      if (json['symbol'] == null || json['price'] == null || json['change24h'] == null || json['changePercent24h'] == null) {
        throw Exception('Missing required field in MarketData JSON');
      }
      final symbol = json['symbol'];
      final price = json['price'];
      final change24h = json['change24h'];
      final changePercent24h = json['changePercent24h'];
      final volume = json['volume'] ?? 0.0;

      if (symbol is! String) throw Exception('symbol must be a String');
      if (price is! num) throw Exception('price must be a number');
      if (change24h is! num) throw Exception('change24h must be a number');
      if (changePercent24h is! num) throw Exception('changePercent24h must be a number');
      if (volume is! num) throw Exception('volume must be a number');

      return MarketData(
        symbol: symbol,
        price: price.toDouble(),
        change24h: change24h.toDouble(),
        changePercent24h: changePercent24h.toDouble(),
        volume: volume.toDouble(),
      );
    } catch (e) {
      throw Exception('Failed to parse MarketData: $e');
    }
  }
}
