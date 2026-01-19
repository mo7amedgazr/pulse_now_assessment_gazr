import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/portfolio_provider.dart';
import '../models/portfolio_model.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PortfolioProvider>(context, listen: false).loadPortfolioData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PortfolioProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) return _buildLoading();
        if (provider.error != null) return _buildError(provider.error!);
        if (provider.portfolioData == null) return _buildEmpty();
        return _buildSummaryCard(provider.portfolioData!);
      },
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              'Error: $error',
              style: const TextStyle(fontSize: 16, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Provider.of<PortfolioProvider>(context, listen: false).loadPortfolioData(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_wallet, size: 48, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No portfolio data available.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(PortfolioData data) {
    final currencyFormat = NumberFormat.currency(symbol: "\$", decimalDigits: 2);
    final isPnlPositive = data.totalPnl > 0;
    final isPnlNegative = data.totalPnl < 0;
    final pnlColor = isPnlPositive
        ? Colors.green
        : isPnlNegative
            ? Colors.red
            : Colors.grey;

    return Center(
      child: Card(
        elevation: 6,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Portfolio Summary',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
              ),
              const SizedBox(height: 24),
              _buildSummaryRow('Total Value', currencyFormat.format(data.totalValue), Colors.blue),
              const SizedBox(height: 12),
              _buildSummaryRow(
                'Total PnL',
                '${data.totalPnl > 0 ? '+' : data.totalPnl < 0 ? '-' : ''}${currencyFormat.format(data.totalPnl.abs())}',
                pnlColor,
              ),
              const SizedBox(height: 8),
              _buildSummaryRow(
                'PnL (%)',
                '${data.totalPnlPercent > 0 ? '+' : data.totalPnlPercent < 0 ? '-' : ''}${data.totalPnlPercent.abs().toStringAsFixed(2)}%',
                pnlColor,
              ),
              const SizedBox(height: 8),
              _buildSummaryRow('Total Holdings', data.totalHoldings.toString(), Colors.deepPurple),
              const SizedBox(height: 16),
              Text(
                'Last updated: ${DateFormat.yMMMd().add_jm().format(data.lastUpdated.toLocal())}',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Builder(
          builder: (context) => Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
