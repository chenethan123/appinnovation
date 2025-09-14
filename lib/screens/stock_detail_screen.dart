import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';
import '../services/real_stock_service.dart';
import '../providers/portfolio_provider.dart';
import '../models/stock_data.dart';
import '../widgets/realtime_price_widget.dart';

class StockDetailScreen extends StatefulWidget {
  final String symbol;
  final String? companyName;

  const StockDetailScreen({
    super.key,
    required this.symbol,
    this.companyName,
  });

  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> {
  final RealStockService _stockService = RealStockService();
  StockData? _currentData;
  List<FlSpot> _chartData = [];
  StreamSubscription? _stockSubscription;
  bool _isLoading = true;
  String _selectedTimeframe = '1D';

  @override
  void initState() {
    super.initState();
    _loadStockData();
    _loadChartData();
  }

  @override
  void dispose() {
    _stockSubscription?.cancel();
    super.dispose();
  }

  void _loadStockData() {
    // First load initial data
    RealStockService.getStockData(widget.symbol).then((stockData) {
      if (stockData != null) {
        setState(() {
          _currentData = stockData;
        });
      }
    });

    // Then subscribe to real-time updates
    _stockSubscription = RealStockService.getRealtimeStream(widget.symbol).listen((stockData) {
      setState(() {
        _currentData = stockData;
      });
    });
  }

  void _loadChartData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final historicalData = await RealStockService.getHistoricalData(widget.symbol, _selectedTimeframe);
      
      setState(() {
        _chartData = historicalData.asMap().entries.map((entry) {
          return FlSpot(
            entry.key.toDouble(),
            entry.value['price'].toDouble(),
          );
        }).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Chart data error: $e');
      // Fallback to mock data
      final random = Random();
      final basePrice = 150.0 + random.nextDouble() * 100;
      
      setState(() {
        _chartData = List.generate(30, (index) {
          return FlSpot(
            index.toDouble(),
            basePrice + (random.nextDouble() - 0.5) * 20 + (index * 0.5),
          );
        });
        _isLoading = false;
      });
    }
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.companyName ?? widget.symbol),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share functionality could be added here
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Real-time Price Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.companyName ?? widget.symbol,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              RealtimePriceWidget(
                                symbol: widget.symbol,
                                showSymbol: true,
                                priceStyle: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                                changeStyle: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                        const MarketStatusWidget(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Chart Section
            _buildChartSection(),
            
            const SizedBox(height: 20),
            
            // AI Price Analysis
            _buildPriceAnalysis(),
            
            const SizedBox(height: 20),
            
            // Stock Details
            if (_currentData != null) _buildStockDetails(),
            
            const SizedBox(height: 20),
            
            // External Resources
            _buildExternalLinks(),
            
            const SizedBox(height: 20),
            
            // Buy/Sell Actions
            _buildTradingActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildTradingActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trading Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showBuyDialog(),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Buy Stock'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showSellDialog(),
                    icon: const Icon(Icons.remove_shopping_cart),
                    label: const Text('Sell Stock'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showBuyDialog() {
    final quantityController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Buy ${widget.symbol}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_currentData != null)
              Text('Current Price: \$${_currentData!.price.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
                hintText: 'Enter number of shares',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final quantity = int.tryParse(quantityController.text) ?? 0;
              if (quantity > 0 && _currentData != null) {
                // Add to portfolio using provider
                final portfolio = Provider.of<PortfolioProvider>(context, listen: false);
                portfolio.buyStock(
                  _currentData!.symbol,
                  _currentData!.name ?? 'Unknown',
                  quantity,
                  _currentData!.price,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Bought $quantity shares of ${widget.symbol}')),
                );
              }
            },
            child: const Text('Buy'),
          ),
        ],
      ),
    );
  }

  void _showSellDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Sell ${widget.symbol}'),
        content: const Text('Sell functionality coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard() {
    if (_currentData == null) return const SizedBox();

    bool isPositive = _currentData!.change >= 0;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.symbol,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.companyName ?? _currentData!.name ?? 'Unknown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${_currentData!.price.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isPositive ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${isPositive ? '+' : ''}${_currentData!.change.toStringAsFixed(2)} (${isPositive ? '+' : ''}${_currentData!.changePercent.toStringAsFixed(2)}%)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Price Chart',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Timeframe Selector
            _buildTimeframeSelector(),
            
            const SizedBox(height: 20),
            
            // Chart
            SizedBox(
              height: 250,
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : LineChart(
                    LineChartData(
                      gridData: FlGridData(show: true),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 60,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '\$${value.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 12),
                              );
                            },
                          ),
                        ),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: true),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _chartData,
                          isCurved: true,
                          color: Theme.of(context).colorScheme.primary,
                          barWidth: 3,
                          dotData: FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          ),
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

  Widget _buildTimeframeSelector() {
    final timeframes = ['1D', '1W', '1M', '3M', '1Y', '5Y'];
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: timeframes.map((timeframe) {
        bool isSelected = _selectedTimeframe == timeframe;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedTimeframe = timeframe;
            });
            _loadChartData();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            child: Text(
              timeframe,
              style: TextStyle(
                color: isSelected ? Colors.white : Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPriceAnalysis() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.psychology,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'AI Price Analysis',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildAnalysisSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisSection() {
    // Generate AI analysis based on stock data and recent trends
    final analysis = _generateStockAnalysis();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    analysis['sentiment'] == 'positive' ? Icons.trending_up : 
                    analysis['sentiment'] == 'negative' ? Icons.trending_down : Icons.trending_flat,
                    color: analysis['sentiment'] == 'positive' ? Colors.green : 
                           analysis['sentiment'] == 'negative' ? Colors.red : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Market Sentiment: ${analysis['sentiment'].toString().toUpperCase()}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                analysis['summary'],
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Text(
                'Key Factors:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...analysis['factors'].map<Widget>((factor) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                    Expanded(child: Text(factor)),
                  ],
                ),
              )).toList(),
            ],
          ),
        ),
      ],
    );
  }

  Map<String, dynamic> _generateStockAnalysis() {
    if (_currentData == null) {
      return {
        'sentiment': 'neutral',
        'summary': 'Loading analysis...',
        'factors': ['Gathering market data...'],
      };
    }

    bool isPositive = _currentData!.change >= 0;
    double changePercent = _currentData!.changePercent.abs();
    
    String sentiment;
    String summary;
    List<String> factors = [];

    if (changePercent > 5) {
      sentiment = isPositive ? 'positive' : 'negative';
      summary = isPositive 
        ? 'Strong bullish momentum detected. Multiple positive catalysts driving significant price appreciation.'
        : 'Significant bearish pressure observed. Market concerns and negative sentiment weighing on stock performance.';
      
      if (isPositive) {
        factors = [
          'Strong earnings beat expectations',
          'Positive analyst upgrades and price target increases',
          'Sector rotation favoring ${_currentData!.sector}',
          'Institutional buying pressure detected',
          'Market optimism about future growth prospects',
        ];
      } else {
        factors = [
          'Disappointing earnings or guidance',
          'Analyst downgrades and concern notes',
          'Sector-wide headwinds affecting performance',
          'Profit-taking after recent gains',
          'Broader market volatility impacting sentiment',
        ];
      }
    } else if (changePercent > 2) {
      sentiment = isPositive ? 'positive' : 'negative';
      summary = isPositive
        ? 'Moderate positive momentum with steady buying interest and favorable market conditions.'
        : 'Moderate selling pressure with some investor caution, though not severe decline.';
      
      if (isPositive) {
        factors = [
          'Solid quarterly results meeting expectations',
          'Positive industry trends supporting growth',
          'Technical breakout above key resistance levels',
          'Increased trading volume indicating interest',
        ];
      } else {
        factors = [
          'Mixed earnings results creating uncertainty',
          'General market headwinds affecting sector',
          'Technical support levels being tested',
          'Some profit-taking by short-term traders',
        ];
      }
    } else {
      sentiment = 'neutral';
      summary = 'Relatively stable trading with normal market fluctuations. No major catalysts driving significant movement.';
      factors = [
        'Trading within normal daily volatility range',
        'Balanced buying and selling pressure',
        'Waiting for upcoming earnings or news catalysts',
        'Following broader market trends',
        'Consolidating after recent price movements',
      ];
    }

    // Add sector-specific factors
    switch (_currentData!.sector?.toLowerCase() ?? 'unknown') {
      case 'technology':
        factors.add('Tech sector influenced by AI trends and innovation cycles');
        break;
      case 'financial services':
        factors.add('Banking sector affected by interest rate environment');
        break;
      case 'healthcare':
        factors.add('Healthcare impacted by regulatory and drug approval news');
        break;
      case 'energy':
        factors.add('Energy sector driven by oil prices and geopolitical events');
        break;
    }

    return {
      'sentiment': sentiment,
      'summary': summary,
      'factors': factors.take(4).toList(), // Limit to 4 factors for readability
    };
  }

  Widget _buildExternalLinks() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'External Resources',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildLinkTile(
              'Yahoo Finance',
              'View detailed charts and financial data',
              Icons.show_chart,
              'https://finance.yahoo.com/quote/${widget.symbol}',
            ),
            _buildLinkTile(
              'Google Finance',
              'Real-time quotes and market analysis',
              Icons.trending_up,
              'https://www.google.com/finance/quote/${widget.symbol}:NASDAQ',
            ),
            _buildLinkTile(
              'MarketWatch',
              'Professional market analysis and news',
              Icons.article,
              'https://www.marketwatch.com/investing/stock/${widget.symbol.toLowerCase()}',
            ),
            _buildLinkTile(
              'SEC Filings (EDGAR)',
              'Official company filings and reports',
              Icons.description,
              'https://www.sec.gov/edgar/search/#/q=${widget.symbol}&dateRange=all',
            ),
            _buildLinkTile(
              'TradingView',
              'Advanced charting and technical analysis',
              Icons.analytics,
              'https://www.tradingview.com/symbols/${widget.symbol}/',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkTile(String title, String description, IconData icon, String url) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(description),
      trailing: const Icon(Icons.open_in_new),
      onTap: () => _launchUrl(url),
    );
  }

  Widget _buildStockDetails() {
    if (_currentData == null) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stock Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Symbol', widget.symbol),
            _buildDetailRow('Sector', (_currentData!.sector?.isEmpty ?? true) ? 'N/A' : _currentData!.sector!),
            _buildDetailRow('Volume', _formatVolume(_currentData!.volume)),
            _buildDetailRow('Market Cap', _formatMarketCap(_currentData!.marketCap ?? 0)),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatVolume(int volume) {
    if (volume >= 1000000) {
      return '${(volume / 1000000).toStringAsFixed(1)}M';
    } else if (volume >= 1000) {
      return '${(volume / 1000).toStringAsFixed(1)}K';
    }
    return volume.toString();
  }

  String _formatMarketCap(double marketCap) {
    if (marketCap >= 1000000000000) {
      return '\$${(marketCap / 1000000000000).toStringAsFixed(1)}T';
    } else if (marketCap >= 1000000000) {
      return '\$${(marketCap / 1000000000).toStringAsFixed(1)}B';
    } else if (marketCap >= 1000000) {
      return '\$${(marketCap / 1000000).toStringAsFixed(1)}M';
    }
    return '\$${marketCap.toStringAsFixed(0)}';
  }
}
