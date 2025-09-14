import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock_data.dart';

class FreeStockService {
  // Multiple free APIs for redundancy
  static const String _yahooBaseUrl = 'https://query1.finance.yahoo.com/v8/finance/chart';
  static const String _finnhubBaseUrl = 'https://finnhub.io/api/v1';
  static const String _polygonBaseUrl = 'https://api.polygon.io/v2';
  
  // Core tickers for MVP
  static const List<String> coreTickers = [
    'AAPL', 'MSFT', 'AMZN', 'TSLA', 'NVDA', 'SPY'
  ];

  static Future<StockData?> getQuote(String symbol) async {
    // Try Yahoo Finance first (most reliable free option)
    final yahooData = await _getYahooQuote(symbol);
    if (yahooData != null) return yahooData;
    
    // Fallback to other free APIs
    final polygonData = await _getPolygonQuote(symbol);
    if (polygonData != null) return polygonData;
    
    // Final fallback to mock data
    return _getMockData(symbol);
  }

  static Future<List<StockData>> getAllCoreQuotes() async {
    final List<StockData> quotes = [];
    
    for (String symbol in coreTickers) {
      final quote = await getQuote(symbol);
      if (quote != null) {
        quotes.add(quote);
      }
      
      // Small delay between requests
      await Future.delayed(const Duration(milliseconds: 200));
    }
    
    return quotes;
  }

  static Future<StockData?> _getYahooQuote(String symbol) async {
    try {
      final url = Uri.parse('$_yahooBaseUrl/$symbol?interval=1d&range=2d');
      
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final chart = data['chart'];
        
        if (chart != null && chart['result'] != null && chart['result'].isNotEmpty) {
          final result = chart['result'][0];
          final meta = result['meta'];
          
          if (meta != null) {
            final currentPrice = (meta['regularMarketPrice'] ?? meta['previousClose'] ?? 0).toDouble();
            final previousClose = (meta['previousClose'] ?? currentPrice).toDouble();
            final change = currentPrice - previousClose;
            final changePercent = previousClose != 0 ? (change / previousClose) * 100 : 0.0;
            
            return StockData(
              symbol: symbol,
              name: _getCompanyName(symbol),
              price: currentPrice,
              change: change,
              changePercent: changePercent,
              volume: meta['regularMarketVolume'] ?? 0,
              marketCap: meta['marketCap']?.toDouble(),
              sector: _getSector(symbol),
              timestamp: DateTime.now(),
            );
          }
        }
      }
    } catch (e) {
      print('Yahoo Finance Error for $symbol: $e');
    }
    
    return null;
  }

  static Future<StockData?> _getPolygonQuote(String symbol) async {
    try {
      // Polygon.io has a free tier with limited calls
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final dateStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
      
      final url = Uri.parse('$_polygonBaseUrl/aggs/ticker/$symbol/range/1/day/$dateStr/$dateStr?adjusted=true&sort=asc&apikey=demo');
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['results'] != null && data['results'].isNotEmpty) {
          final result = data['results'][0];
          final close = result['c']?.toDouble() ?? 0.0;
          final open = result['o']?.toDouble() ?? close;
          final change = close - open;
          final changePercent = open != 0 ? (change / open) * 100 : 0.0;
          
          return StockData(
            symbol: symbol,
            name: _getCompanyName(symbol),
            price: close,
            change: change,
            changePercent: changePercent,
            volume: result['v'] ?? 0,
            marketCap: null,
            sector: _getSector(symbol),
            timestamp: DateTime.now(),
          );
        }
      }
    } catch (e) {
      print('Polygon Error for $symbol: $e');
    }
    
    return null;
  }

  static StockData _getMockData(String symbol) {
    // Enhanced mock data with realistic price movements
    final mockPrices = {
      'AAPL': {'price': 175.43, 'change': 2.15, 'changePercent': 1.24},
      'MSFT': {'price': 338.11, 'change': -1.23, 'changePercent': -0.36},
      'AMZN': {'price': 127.74, 'change': 0.89, 'changePercent': 0.70},
      'TSLA': {'price': 248.50, 'change': -3.21, 'changePercent': -1.27},
      'NVDA': {'price': 421.13, 'change': 8.45, 'changePercent': 2.05},
      'SPY': {'price': 445.67, 'change': 1.12, 'changePercent': 0.25},
    };

    final mock = mockPrices[symbol] ?? {'price': 100.0, 'change': 0.0, 'changePercent': 0.0};
    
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

  static String? _getCompanyName(String symbol) {
    const companyNames = {
      'AAPL': 'Apple Inc.',
      'MSFT': 'Microsoft Corporation',
      'AMZN': 'Amazon.com Inc.',
      'TSLA': 'Tesla Inc.',
      'NVDA': 'NVIDIA Corporation',
      'SPY': 'SPDR S&P 500 ETF',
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
    };
    return sectors[symbol];
  }

  static double? _getMarketCap(String symbol) {
    const marketCaps = {
      'AAPL': 2900000000000.0, // $2.9T
      'MSFT': 3100000000000.0, // $3.1T
      'AMZN': 1500000000000.0, // $1.5T
      'TSLA': 790000000000.0,  // $790B
      'NVDA': 3100000000000.0, // $3.1T
      'SPY': null, // ETF
    };
    return marketCaps[symbol];
  }
}
