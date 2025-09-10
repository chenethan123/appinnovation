import 'package:flutter/material.dart';

class TrendingStocksCard extends StatelessWidget {
  const TrendingStocksCard({super.key});

  @override
  Widget build(BuildContext context) {
    final trendingStocks = [
      {'symbol': 'AAPL', 'name': 'Apple', 'price': 227.52, 'change': -2.1},
      {'symbol': 'TSLA', 'name': 'Tesla', 'price': 238.59, 'change': 3.4},
      {'symbol': 'NVDA', 'name': 'NVIDIA', 'price': 125.61, 'change': -1.2},
      {'symbol': 'MSFT', 'name': 'Microsoft', 'price': 415.26, 'change': 0.8},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trending Stocks',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...trendingStocks.map((stock) => _buildStockItem(context, stock)),
          ],
        ),
      ),
    );
  }

  Widget _buildStockItem(BuildContext context, Map<String, dynamic> stock) {
    bool isPositive = stock['change'] >= 0;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: Text(
              stock['symbol'].substring(0, 2),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stock['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  stock['symbol'],
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${stock['price'].toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '${isPositive ? '+' : ''}${stock['change'].toStringAsFixed(1)}%',
                style: TextStyle(
                  color: isPositive ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
