import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/portfolio_provider.dart';
import '../services/real_stock_service.dart';
import '../models/stock_data.dart';
import '../widgets/realtime_price_widget.dart';
import 'stock_detail_screen.dart';
import 'stock_search_screen.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Consumer<PortfolioProvider>(
        builder: (context, portfolio, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Portfolio Overview
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Portfolio Overview',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: _buildStatColumn(
                                context,
                                'Total Value',
                                NumberFormat.currency(symbol: '\$').format(portfolio.totalPortfolioValue),
                                Colors.blue,
                              ),
                            ),
                            Expanded(
                              child: _buildStatColumn(
                                context,
                                'Cash Balance',
                                NumberFormat.currency(symbol: '\$').format(portfolio.balance),
                                Colors.green,
                              ),
                            ),
                            Expanded(
                              child: _buildStatColumn(
                                context,
                                'Gain/Loss',
                                '${portfolio.totalGainLoss >= 0 ? '+' : ''}\$${portfolio.totalGainLoss.toStringAsFixed(2)}',
                                portfolio.totalGainLoss >= 0 ? Colors.green : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Positions
                Text(
                  'Your Positions',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                
                if (portfolio.positions.isEmpty)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => StockSearchScreen(),
                        ),
                      );
                    },
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.trending_up,
                                size: 64,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No positions yet',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Start trading to build your portfolio',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  ...portfolio.positions.map((position) => _buildPositionCard(context, position)),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBuyDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Buy Stock'),
      ),
    );
  }

  Widget _buildStatColumn(BuildContext context, String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildPositionCard(BuildContext context, Position position) {
    bool isPositive = position.gainLoss >= 0;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            position.symbol.substring(0, 2),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          position.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${position.shares} shares @ \$${position.avgPrice.toStringAsFixed(2)}',
          overflow: TextOverflow.ellipsis,
        ),
        trailing: SizedBox(
          width: 120,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              RealtimePriceWidget(
                symbol: position.symbol,
                showSymbol: false,
                priceStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                changeStyle: const TextStyle(fontSize: 12),
              ),
              Text(
                '${position.shares} shares',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '${isPositive ? '+' : ''}\$${position.gainLoss.toStringAsFixed(2)} (${position.gainLossPercent.toStringAsFixed(1)}%)',
                style: TextStyle(
                  color: isPositive ? Colors.green : Colors.red,
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        onTap: () => _showStockDetails(context, position),
      ),
    );
  }

  void _showBuyDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StockSearchScreen(),
      ),
    );
  }

  void _showStockDetails(BuildContext context, Position position) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(position.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Symbol: ${position.symbol}'),
            Text('Shares: ${position.shares}'),
            Text('Average Price: \$${position.avgPrice.toStringAsFixed(2)}'),
            Text('Current Price: \$${position.currentPrice.toStringAsFixed(2)}'),
            Text('Total Value: \$${position.totalValue.toStringAsFixed(2)}'),
            Text(
              'Gain/Loss: ${position.gainLoss >= 0 ? '+' : ''}\$${position.gainLoss.toStringAsFixed(2)}',
              style: TextStyle(
                color: position.gainLoss >= 0 ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement sell functionality
              Navigator.pop(context);
            },
            child: const Text('Sell'),
          ),
        ],
      ),
    );
  }

}
