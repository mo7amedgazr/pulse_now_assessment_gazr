import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/market_data_model.dart';

class MarketDataDetailScreen extends StatelessWidget {
  final MarketData data;

  const MarketDataDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: "\$", decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: Text(data.symbol),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.symbol,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Price: ',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      currencyFormat.format(data.price),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      '24h Change: ',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      '${data.change24h > 0 ? '+' : data.change24h < 0 ? '-' : ''}${data.change24h.abs().toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        color: data.change24h > 0
                            ? Colors.green
                            : data.change24h < 0
                                ? Colors.red
                                : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${data.changePercent24h > 0 ? '+' : data.changePercent24h < 0 ? '-' : ''}${data.changePercent24h.abs().toStringAsFixed(2)}%)',
                      style: TextStyle(
                        fontSize: 16,
                        color: data.changePercent24h > 0
                            ? Colors.green
                            : data.changePercent24h < 0
                                ? Colors.red
                                : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Volume: ',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      NumberFormat.compactCurrency(symbol: "\$", decimalDigits: 0).format(data.volume),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
                // Add more fields here if available, e.g., marketCap
              ],
            ),
          ),
        ),
      ),
    );
  }
}
