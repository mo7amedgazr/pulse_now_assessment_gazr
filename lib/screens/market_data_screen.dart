import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/market_data_model.dart';
import '../providers/market_data_provider.dart';
import '../providers/analytics_provider.dart';
import 'market_data_detail_screen.dart';

class MarketDataScreen extends StatefulWidget {
  const MarketDataScreen({super.key});

  @override
  State<MarketDataScreen> createState() => _MarketDataScreenState();
}

class _MarketDataScreenState extends State<MarketDataScreen> {
  // --- State and initialization ---

  @override
  void initState() {
    super.initState();
    // Load market data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MarketDataProvider>(context, listen: false).loadMarketData();
      Provider.of<AnalyticsProvider>(context, listen: false).logEvent(
        'screen_view',
        {'screen': 'MarketDataScreen'},
      );
    });
  }

  String _searchQuery = '';
  String _sortBy = 'Symbol'; // Options: Symbol, Price, Change

  // --- Main build method: handles UI state, filtering, and sorting ---

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: "\$", decimalDigits: 2);
    return Consumer<MarketDataProvider>(
      builder: (context, provider, child) {
        
        // Filter and sort logic
        List<MarketData> filtered = provider.marketData.where((data) {
          final q = _searchQuery.trim().toLowerCase();
          return q.isEmpty ||
            data.symbol.toLowerCase().contains(q) ||
            data.price.toString().contains(q) ||
            data.change24h.toString().contains(q) ||
            data.changePercent24h.toString().contains(q);
        }).toList();

        filtered.sort((a, b) {
          switch (_sortBy) {
            case 'Price':
              return b.price.compareTo(a.price);
            case 'Change':
              return b.change24h.compareTo(a.change24h);
            case 'Symbol':
            default:
              return a.symbol.compareTo(b.symbol);
          }
        });

        return Column(
          children: [
            // --- Search and Sort Bar ---
            _buildSearchAndSortBar(),
            const SizedBox(height: 6),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeIn,
                switchOutCurve: Curves.easeOut,
                // --- Conditional UI: Loading, Error, Empty, or Data List ---
                child: provider.isLoading
                    ? _buildLoadingState()
                    : provider.error != null
                        ? _buildErrorState(provider)
                        : provider.marketData.isEmpty
                            ? _buildEmptyState()
                            : _buildMarketDataList(filtered, currencyFormat),
              ),
            ),
          ],
        );
      },
    );
  }

  // --- Widget: Shows loading spinner while data is loading ---
  Widget _buildLoadingState() {
    return const Center(
      key: ValueKey('loading'),
      child: CircularProgressIndicator(),
    );
  }

  // --- Widget: Shows empty state when no market data is available ---
  Widget _buildEmptyState() {
    return const Center(
      key: ValueKey('empty'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hourglass_empty, size: 48, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No market data available.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // --- Widget: Displays the market data list with refresh and color-coded changes ---
  Widget _buildMarketDataList(List<MarketData> filtered, NumberFormat currencyFormat) {
    return RefreshIndicator(
      key: const ValueKey('list'),
      onRefresh: Provider.of<MarketDataProvider>(context, listen: false).loadMarketData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        itemCount: filtered.length,
        itemExtent: 88.0,
        itemBuilder: (context, index) {
          final data = filtered[index];
          final bool isPositive = data.change24h > 0;
          final bool isNegative = data.change24h < 0;
          final Color changeColor = isPositive
              ? Colors.green
              : isNegative
                  ? Colors.red
                  : Colors.grey;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MarketDataDetailScreen(data: data),
                    ),
                  );
                },
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade50,
                  child: Text(
                    data.symbol.split('/').first,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue),
                  ),
                ),
                title: Text(
                  data.symbol,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Price: ${currencyFormat.format(data.price)}',
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${data.change24h > 0 ? '+' : data.change24h < 0 ? '-' : ''}${data.change24h.abs().toStringAsFixed(2)}',
                      style: TextStyle(
                        color: changeColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${data.changePercent24h > 0 ? '+' : data.changePercent24h < 0 ? '-' : ''}${data.changePercent24h.abs().toStringAsFixed(2)}%',
                      style: TextStyle(
                        color: changeColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- Widget: Shows error state with retry option and analytics logging ---
  Widget _buildErrorState(MarketDataProvider provider) {
    return Center(
      key: const ValueKey('error'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Builder(
              builder: (context) {
                // Log error to analytics
                Provider.of<AnalyticsProvider>(context, listen: false).logEvent(
                  'market_data_error',
                  {'error': provider.error ?? 'Unknown error'},
                );
                return Text(
                  'Error: ${provider.error}',
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                  textAlign: TextAlign.center,
                );
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: provider.isLoading
                  ? null
                  : () => provider.loadMarketData(),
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

  // --- Widget: Search and sorting bar for filtering and sorting market data ---
  Widget _buildSearchAndSortBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search symbol, price, change...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<String>(
            value: _sortBy,
            items: const [
              DropdownMenuItem(value: 'Symbol', child: Text('Symbol')),
              DropdownMenuItem(value: 'Price', child: Text('Price')),
              DropdownMenuItem(value: 'Change', child: Text('Change')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _sortBy = value);
            },
          ),
        ],
      ),
    );
  }
}
