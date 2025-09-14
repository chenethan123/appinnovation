import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/portfolio_provider.dart';
import '../services/yahoo_finance_service.dart';
import '../models/stock_data.dart';
import 'stock_detail_screen.dart';

class StockSearchScreen extends StatefulWidget {
  const StockSearchScreen({super.key});

  @override
  State<StockSearchScreen> createState() => _StockSearchScreenState();
}

class _StockSearchScreenState extends State<StockSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _sharesController = TextEditingController();
  List<StockData> _searchResults = [];
  List<StockData> _popularStocks = [];
  StockData? _selectedStock;
  bool _isLoading = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadPopularStocks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _sharesController.dispose();
    super.dispose();
  }

  void _loadPopularStocks() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final stocks = await YahooFinanceService.getAllPopularQuotes();
      setState(() {
        _popularStocks = stocks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _searchStock(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults.clear();
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final stock = await YahooFinanceService.searchStock(query.trim());
      setState(() {
        _searchResults = stock != null ? [stock] : [];
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _searchResults.clear();
        _isSearching = false;
      });
    }
  }

  void _selectStock(StockData stock) {
    setState(() {
      _selectedStock = stock;
      _searchController.text = '${stock.symbol} - ${stock.name ?? 'Unknown Company'}';
      _searchResults.clear();
    });
  }

  void _buyStock() {
    if (_selectedStock == null) return;
    
    int shares = int.tryParse(_sharesController.text) ?? 0;
    if (shares <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid number of shares')),
      );
      return;
    }

    double totalCost = shares * _selectedStock!.price;
    double currentBalance = context.read<PortfolioProvider>().balance;
    
    if (totalCost > currentBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Insufficient funds. Need \$${totalCost.toStringAsFixed(2)}, have \$${currentBalance.toStringAsFixed(2)}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<PortfolioProvider>().buyStock(
      _selectedStock!.symbol,
      _selectedStock!.name ?? _selectedStock!.symbol,
      shares,
      _selectedStock!.price,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Successfully bought $shares shares of ${_selectedStock!.symbol}'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buy Stock'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stock Search
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search stock symbol',
                  hintText: 'e.g., AAPL, GOOGL, TSLA',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _isSearching 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                ),
                onChanged: _searchStock,
              ),
              const SizedBox(height: 16),
              
              // Search Results or Popular Stocks
              Flexible(
                flex: 3,
                child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              _searchResults.isNotEmpty ? 'Search Results' : 'Popular Stocks',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Flexible(
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: _searchResults.isNotEmpty ? _searchResults.length : _popularStocks.length,
                              itemBuilder: (context, index) {
                                final stock = _searchResults.isNotEmpty ? _searchResults[index] : _popularStocks[index];
                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Theme.of(context).colorScheme.primary,
                                    child: Text(
                                      stock.symbol.length >= 2 ? stock.symbol.substring(0, 2) : stock.symbol,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    stock.name ?? stock.symbol,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${stock.symbol} • ${stock.sector ?? 'Unknown'}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: SizedBox(
                                    width: 120,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '\$${stock.price.toStringAsFixed(2)}',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          '${stock.change >= 0 ? '+' : ''}\$${stock.change.toStringAsFixed(2)} (${stock.changePercent.toStringAsFixed(2)}%)',
                                          style: TextStyle(
                                            color: stock.change >= 0 ? Colors.green : Colors.red,
                                            fontSize: 12,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  onTap: () => _selectStock(stock),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
              ),
              
              // Info Card
              if (_selectedStock == null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'How to Buy Stocks',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Tap any stock above to select it for purchase',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              
              // Selected Stock & Purchase
              if (_selectedStock != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selected Stock',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              child: Text(
                                _selectedStock!.symbol.substring(0, 2),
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
                                    _selectedStock!.name ?? _selectedStock!.symbol,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  Text('${_selectedStock!.symbol} • \$${_selectedStock!.price.toStringAsFixed(2)}'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _sharesController,
                          decoration: const InputDecoration(
                            labelText: 'Number of Shares',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.numbers),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        Consumer<PortfolioProvider>(
                          builder: (context, portfolio, child) {
                            int shares = int.tryParse(_sharesController.text) ?? 0;
                            double totalCost = shares * _selectedStock!.price;
                          
                            return Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Total Cost:'),
                                    Text('\$${totalCost.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Available Balance:'),
                                    Text('\$${portfolio.balance.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: _selectedStock != null ? _buyStock : null,
                                    icon: const Icon(Icons.shopping_cart),
                                    label: const Text('Buy Stock'),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              
              // Portfolio Settings - Only show if no stock selected
              if (_selectedStock == null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Portfolio Settings',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Consumer<PortfolioProvider>(
                          builder: (context, portfolio, child) {
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('Starting Balance: \$${portfolio.initialBalance.toStringAsFixed(0)}'),
                                    ),
                                    TextButton(
                                      onPressed: () => _showBalanceDialog(context),
                                      child: const Text('Change'),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('Current Balance: \$${portfolio.balance.toStringAsFixed(2)}'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title: const Text('Reset Portfolio'),
                                            content: const Text('This will reset your portfolio to the initial balance and remove all positions. Are you sure?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(context),
                                                child: const Text('Cancel'),
                                              ),
                                              ElevatedButton(
                                                onPressed: () {
                                                  portfolio.resetPortfolio();
                                                  Navigator.pop(context);
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(content: Text('Portfolio reset successfully')),
                                                  );
                                                },
                                                child: const Text('Reset'),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      child: const Text('Reset'),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }

  void _showBalanceDialog(BuildContext context) {
    final TextEditingController balanceController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Initial Balance'),
        content: TextField(
          controller: balanceController,
          decoration: const InputDecoration(
            labelText: 'Initial Balance (\$)',
            border: OutlineInputBorder(),
            prefixText: '\$',
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              double newBalance = double.tryParse(balanceController.text) ?? 0;
              if (newBalance > 0) {
                context.read<PortfolioProvider>().setInitialBalance(newBalance);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Initial balance set to \$${newBalance.toStringAsFixed(0)}')),
                );
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }
}
