# MarketAI Flutter Coding Standards

## Widget Architecture Rules

### StatefulWidget Requirements
```dart
// ALWAYS include mounted check before setState
Future<void> _loadData() async {
  if (!mounted) return;
  setState(() {
    _isLoading = true;
  });
  
  try {
    // API calls here
    if (!mounted) return;
    setState(() {
      _data = result;
      _isLoading = false;
    });
  } catch (e) {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = 'Error: $e';
    });
  }
}
```

### Provider Pattern Standards
```dart
// Use Consumer for reactive UI updates
Consumer<PortfolioProvider>(
  builder: (context, portfolio, child) {
    return Text('Balance: \$${portfolio.balance.toStringAsFixed(2)}');
  },
)

// Use Provider.of for non-UI logic
final portfolio = Provider.of<PortfolioProvider>(context, listen: false);
portfolio.executeTrade(symbol, shares, price);
```

## Service Layer Rules

### API Service Pattern
```dart
class YahooFinanceService {
  static const String _baseUrl = 'https://query1.finance.yahoo.com/v8/finance/chart';
  
  // ALWAYS use coreTickers constant
  static const List<String> coreTickers = ['AAPL', 'MSFT', 'AMZN', 'TSLA', 'NVDA'];
  
  static Future<StockData?> getQuote(String symbol) async {
    try {
      // Include User-Agent header for Yahoo Finance
      final response = await http.get(url, headers: {
        'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36',
      });
      
      if (response.statusCode == 200) {
        // Parse and return StockData
      }
    } catch (e) {
      print('API Error: $e'); // Log but don't throw
      return null; // Graceful degradation
    }
  }
}
```

## Model Standards

### Data Class Requirements
```dart
class StockData {
  final String symbol;
  final double price;
  final double change;
  final double changePercent;
  final int volume;
  final DateTime timestamp;

  StockData({
    required this.symbol,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.volume,
    required this.timestamp,
  });

  // ALWAYS include fromJson and toJson
  factory StockData.fromJson(Map<String, dynamic> json) {
    return StockData(
      symbol: json['symbol'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      change: (json['change'] ?? 0.0).toDouble(),
      changePercent: (json['changePercent'] ?? 0.0).toDouble(),
      volume: json['volume'] ?? 0,
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'price': price,
      'change': change,
      'changePercent': changePercent,
      'volume': volume,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
```

## Performance Rules

### ML Processing Constraints
```dart
class AdaptiveImpactAnalyzer {
  // NEVER exceed these limits
  static const int _maxProcessingTimeMs = 100;
  static const int _maxContentLength = 2000;
  static const int _maxCacheSize = 100;
  static const int _maxTerms = 500;

  static Future<ImpactAnalysis> analyzeArticle(Article article) async {
    final stopwatch = Stopwatch()..start();
    
    // Truncate content for mobile performance
    final truncatedContent = article.content.length > _maxContentLength 
        ? article.content.substring(0, _maxContentLength)
        : article.content;
    
    try {
      // Process with timeout protection
      if (stopwatch.elapsedMilliseconds > _maxProcessingTimeMs) {
        return _createFallbackAnalysis(article);
      }
      
      // ML processing here
      
    } catch (e) {
      return _createFallbackAnalysis(article);
    }
  }
}
```

## UI Standards

### Educational Disclaimers
```dart
// ALWAYS include in trading-related screens
Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
    borderRadius: BorderRadius.circular(12),
  ),
  child: Row(
    children: [
      Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          'Educational simulation only - Not investment advice',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    ],
  ),
)
```

### Responsive Design Pattern
```dart
Widget build(BuildContext context) {
  final screenWidth = MediaQuery.of(context).size.width;
  final isMobile = screenWidth < 600;
  
  return Padding(
    padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
    child: Text(
      isMobile ? 'Short Text' : 'Full Descriptive Text',
      style: TextStyle(fontSize: isMobile ? 14 : 16),
    ),
  );
}
```
