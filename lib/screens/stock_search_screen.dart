import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/portfolio_provider.dart';
import '../services/company_search_service.dart';
import '../widgets/realtime_price_widget.dart';
import 'stock_detail_screen.dart';

class StockSearchScreen extends StatefulWidget {
  const StockSearchScreen({super.key});

  @override
  State<StockSearchScreen> createState() => _StockSearchScreenState();
}

class _StockSearchScreenState extends State<StockSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _sharesController = TextEditingController();
  List<CompanySearchResult> _searchResults = [];
  CompanySearchResult? _selectedCompany;

  @override
  void dispose() {
    _searchController.dispose();
    _sharesController.dispose();
    super.dispose();
  }

  void _searchCompanies(String query) async {
    final results = await CompanySearchService.searchCompanies(query);
    setState(() {
      _searchResults = results;
    });
  }

  void _selectCompany(CompanySearchResult company) {
    setState(() {
      _selectedCompany = company;
      _searchController.text = company.name;
      _searchResults.clear();
    });
  }

  void _buyStock() {
    if (_selectedCompany == null) return;
    
    int shares = int.tryParse(_sharesController.text) ?? 0;
    if (shares <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid number of shares')),
      );
      return;
    }

    double totalCost = shares * _selectedCompany!.currentPrice;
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
      _selectedCompany!.symbol,
      _selectedCompany!.name,
      shares,
      _selectedCompany!.currentPrice,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Successfully bought $shares shares of ${_selectedCompany!.symbol}'),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company Search
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search company name or symbol',
                hintText: 'e.g., Apple, AAPL, Microsoft',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _searchCompanies,
            ),
            const SizedBox(height: 16),
            
            // Search Results
            if (_searchResults.isNotEmpty)
              Expanded(
                flex: 2,
                child: Card(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final company = _searchResults[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Text(
                            company.symbol.substring(0, 2),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        title: Text(
                          company.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${company.symbol} • ${company.sector}'),
                        trailing: RealtimePriceWidget(
                          symbol: company.symbol,
                          showSymbol: false,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StockDetailScreen(
                                symbol: company.symbol,
                                companyName: company.name,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            
            // Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'How to Buy Stocks',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '1. Tap any stock above to view detailed charts and AI analysis\n'
                      '2. Review price trends and market factors\n'
                      '3. Use the buy button in the stock detail view to purchase',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Selected Company & Purchase
            if (_selectedCompany != null) ...[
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
                              _selectedCompany!.symbol.substring(0, 2),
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
                                  _selectedCompany!.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text('${_selectedCompany!.symbol} • \$${_selectedCompany!.currentPrice.toStringAsFixed(2)}'),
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
                          double totalCost = shares * _selectedCompany!.currentPrice;
                          
                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Total Cost:'),
                                  Text(
                                    '\$${totalCost.toStringAsFixed(2)}',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Available Balance:'),
                                  Text(
                                    '\$${portfolio.balance.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: totalCost > portfolio.balance ? Colors.red : Colors.green,
                                    ),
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
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _selectedCompany != null ? _buyStock : null,
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text('Buy Stock'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
            
            const Spacer(),
            
            // Portfolio Settings
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                        return Row(
                          children: [
                            Expanded(
                              child: Text('Starting Balance: \$${portfolio.initialBalance.toStringAsFixed(0)}'),
                            ),
                            TextButton(
                              onPressed: () => _showBalanceDialog(context),
                              child: const Text('Change'),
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
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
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
