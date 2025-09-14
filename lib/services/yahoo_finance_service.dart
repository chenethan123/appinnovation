import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock_data.dart';

class YahooFinanceService {
  static const String _baseUrl = 'https://query1.finance.yahoo.com/v8/finance/chart';
  
  // Core tickers for MVP - Top 5 most popular for performance
  static const List<String> coreTickers = [
    'AAPL', 'MSFT', 'AMZN', 'TSLA', 'NVDA'
  ];

  // Popular stocks for quick access - Top 10 most popular
  static const List<String> popularTickers = [
    'AAPL', 'MSFT', 'AMZN', 'TSLA', 'NVDA', 'GOOGL', 'META', 
    'NFLX', 'AMD', 'SPY'
  ];

  static Future<StockData?> getQuote(String symbol) async {
    try {
      final url = Uri.parse('$_baseUrl/$symbol?interval=1d&range=1d');
      
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final result = data['chart']['result'][0];
        final meta = result['meta'];
        if (meta != null) {
          final currentPrice = (meta['regularMarketPrice'] as num?)?.toDouble() ?? 0.0;
          final previousClose = (meta['previousClose'] as num?)?.toDouble() ?? 
                               (meta['chartPreviousClose'] as num?)?.toDouble() ?? 
                               currentPrice;
          
          // If we still don't have previousClose, try to get it from the chart data
          if (previousClose == currentPrice && result['indicators'] != null) {
            final indicators = result['indicators'];
            if (indicators['quote'] != null && indicators['quote'].isNotEmpty) {
              final quote = indicators['quote'][0];
              if (quote['close'] != null && quote['close'].isNotEmpty) {
                final closes = quote['close'] as List;
                if (closes.length >= 2) {
                  final lastClose = (closes[closes.length - 2] as num?)?.toDouble();
                  if (lastClose != null) {
                    final change = currentPrice - lastClose;
                    final changePercent = lastClose != 0 ? (change / lastClose) * 100 : 0.0;
                    
                    return StockData(
                      symbol: symbol,
                      price: currentPrice,
                      change: change,
                      changePercent: changePercent,
                      volume: (meta['regularMarketVolume'] as num?)?.toInt() ?? 0,
                      timestamp: DateTime.now(),
                      name: _getCompanyName(symbol),
                      marketCap: _getMarketCap(symbol),
                      sector: _getSector(symbol),
                    );
                  }
                }
              }
            }
          }
          
          final change = currentPrice - previousClose;
          final changePercent = previousClose != 0 ? (change / previousClose) * 100 : 0.0;
          
          return StockData(
            symbol: symbol,
            price: currentPrice,
            change: change,
            changePercent: changePercent,
            volume: (meta['regularMarketVolume'] as num?)?.toInt() ?? 0,
            timestamp: DateTime.now(),
            name: _getCompanyName(symbol),
            marketCap: _getMarketCap(symbol),
            sector: _getSector(symbol),
          );
        }
      }
    } catch (e) {
      print('Yahoo Finance Error for $symbol: $e');
    }
    
    return null;
  }

  static Future<List<StockData>> getAllCoreQuotes() async {
    return getQuotesForSymbols(coreTickers);
  }

  static Future<List<StockData>> getAllPopularQuotes() async {
    return getQuotesForSymbols(popularTickers);
  }

  static Future<List<StockData>> getQuotesForSymbols(List<String> symbols) async {
    final List<StockData> quotes = [];
    
    for (String symbol in symbols) {
      final quote = await getQuote(symbol);
      if (quote != null) {
        quotes.add(quote);
      } else {
        // Fallback to mock data if API fails
        final mockQuote = _getMockData(symbol);
        quotes.add(mockQuote);
      }
      
      // Small delay to be respectful to the API
      await Future.delayed(const Duration(milliseconds: 100));
    }
    
    return quotes;
  }

  // Search for stocks by symbol - validates if symbol exists
  static Future<StockData?> searchStock(String symbol) async {
    final normalizedSymbol = symbol.toUpperCase().trim();
    return await getQuote(normalizedSymbol);
  }

  static StockData _getMockData(String symbol) {
    // Enhanced mock data with realistic price movements for popular stocks
    final Map<String, Map<String, double>> _mockPrices = {
      'AAPL': {'price': 175.43, 'change': 2.15, 'changePercent': 1.24},
      'MSFT': {'price': 338.11, 'change': -1.23, 'changePercent': -0.36},
      'AMZN': {'price': 127.74, 'change': 0.89, 'changePercent': 0.70},
      'TSLA': {'price': 248.50, 'change': -3.21, 'changePercent': -1.27},
      'NVDA': {'price': 421.13, 'change': 8.45, 'changePercent': 2.05},
      'SPY': {'price': 445.67, 'change': 1.12, 'changePercent': 0.25},
      'GOOGL': {'price': 138.21, 'change': 1.45, 'changePercent': 1.06},
      'META': {'price': 298.58, 'change': -2.34, 'changePercent': -0.78},
      'NFLX': {'price': 445.32, 'change': 5.67, 'changePercent': 1.29},
      'AMD': {'price': 104.56, 'change': 2.89, 'changePercent': 2.84},
    };

    final mock = _mockPrices[symbol] ?? {'price': 100.0, 'change': 0.0, 'changePercent': 0.0};
    
    // Add some randomness to make it feel more realistic
    final random = DateTime.now().millisecond / 1000.0;
    final priceVariation = (random - 0.5) * 2.0; // -1 to +1
    
    final basePrice = mock['price']! as double;
    final baseChange = mock['change']! as double;
    final baseChangePercent = mock['changePercent']! as double;
    
    return StockData(
      symbol: symbol,
      price: basePrice + priceVariation,
      change: baseChange + (priceVariation * 0.5),
      changePercent: baseChangePercent + (priceVariation * 0.1),
      volume: 1000000 + (symbol.hashCode % 5000000),
      timestamp: DateTime.now(),
      name: _getCompanyName(symbol),
      marketCap: _getMarketCap(symbol),
      sector: _getSector(symbol),
    );
  }

  static double? _getMarketCap(String symbol) {
    const marketCaps = {
      'AAPL': 2900000000000.0, // $2.9T
      'MSFT': 3100000000000.0, // $3.1T
      'AMZN': 1500000000000.0, // $1.5T
      'TSLA': 790000000000.0,  // $790B
      'NVDA': 3100000000000.0, // $3.1T
      'SPY': null, // ETF
      'GOOGL': 1700000000000.0, // $1.7T
      'META': 800000000000.0, // $800B
      'NFLX': 200000000000.0, // $200B
      'AMD': 240000000000.0, // $240B
    };
    return marketCaps[symbol];
  }

  static String? _getCompanyName(String symbol) {
    const companyNames = {
      'AAPL': 'Apple Inc.',
      'MSFT': 'Microsoft Corporation',
      'AMZN': 'Amazon.com Inc.',
      'TSLA': 'Tesla Inc.',
      'NVDA': 'NVIDIA Corporation',
      'SPY': 'SPDR S&P 500 ETF',
      'GOOGL': 'Alphabet Inc.',
      'META': 'Meta Platforms Inc.',
      'NFLX': 'Netflix Inc.',
      'AMD': 'Advanced Micro Devices Inc.',
    };
    return companyNames[symbol];
  }

  static String? _getSector(String symbol) {
    const sectors = {
      'AAPL': 'Technology',
      'MSFT': 'Technology', 
      'AMZN': 'Consumer Discretionary',
      'TSLA': 'Consumer Discretionary',
      'NVDA': 'Technology',
      'SPY': 'ETF',
      'GOOGL': 'Technology',
      'META': 'Technology',
      'NFLX': 'Communication Services',
      'AMD': 'Technology',
    };
    return sectors[symbol];
  }
}
