import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock_data.dart';

class AlphaVantageService {
  static const String _baseUrl = 'https://www.alphavantage.co/query';
  static const String _apiKey = 'demo'; // Replace with your API key
  
  // Core tickers for MVP
  static const List<String> coreTickers = [
    'AAPL', 'MSFT', 'AMZN', 'TSLA', 'NVDA', 'SPY'
  ];

  static Future<StockData?> getQuote(String symbol) async {
    try {
      final url = Uri.parse(
        '$_baseUrl?function=GLOBAL_QUOTE&symbol=$symbol&apikey=$_apiKey'
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final quote = data['Global Quote'];
        
        if (quote != null) {
          return StockData(
            symbol: quote['01. symbol'] ?? symbol,
            price: double.tryParse(quote['05. price'] ?? '0') ?? 0.0,
            change: double.tryParse(quote['09. change'] ?? '0') ?? 0.0,
            changePercent: _parseChangePercent(quote['10. change percent'] ?? '0%'),
            volume: int.tryParse(quote['06. volume'] ?? '0') ?? 0,
            timestamp: DateTime.now(),
          );
        }
      }
    } catch (e) {
      print('Error fetching quote for $symbol: $e');
    }
    
    // Return mock data as fallback
    return _getMockData(symbol);
  }

  static Future<List<StockData>> getAllCoreQuotes() async {
    final List<StockData> quotes = [];
    
    for (String symbol in coreTickers) {
      final quote = await getQuote(symbol);
      if (quote != null) {
        quotes.add(quote);
      }
      
      // Add delay to respect API rate limits
      await Future.delayed(const Duration(milliseconds: 200));
    }
    
    return quotes;
  }

  static Future<Map<String, dynamic>?> getCompanyOverview(String symbol) async {
    try {
      final url = Uri.parse(
        '$_baseUrl?function=OVERVIEW&symbol=$symbol&apikey=$_apiKey'
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      }
    } catch (e) {
      print('Error fetching overview for $symbol: $e');
    }
    
    return null;
  }

  static double _parseChangePercent(String changePercentStr) {
    // Remove % sign and convert to double
    final cleanStr = changePercentStr.replaceAll('%', '');
    return double.tryParse(cleanStr) ?? 0.0;
  }

  static StockData _getMockData(String symbol) {
    // Mock data for development/fallback
    final mockPrices = {
      'AAPL': {'price': 175.43, 'change': 2.15, 'changePercent': 1.24},
      'MSFT': {'price': 338.11, 'change': -1.23, 'changePercent': -0.36},
      'AMZN': {'price': 127.74, 'change': 0.89, 'changePercent': 0.70},
      'TSLA': {'price': 248.50, 'change': -3.21, 'changePercent': -1.27},
      'NVDA': {'price': 421.13, 'change': 8.45, 'changePercent': 2.05},
      'SPY': {'price': 445.67, 'change': 1.12, 'changePercent': 0.25},
    };

    final mock = mockPrices[symbol] ?? {'price': 100.0, 'change': 0.0, 'changePercent': 0.0};
    
    return StockData(
      symbol: symbol,
      price: mock['price']! as double,
      change: mock['change']! as double,
      changePercent: mock['changePercent']! as double,
      volume: 1000000 + (symbol.hashCode % 5000000),
      timestamp: DateTime.now(),
    );
  }

  // Check if API key is configured
  static bool get isConfigured => _apiKey != 'demo';
  
  // Get API usage info
  static Future<Map<String, dynamic>?> getApiUsage() async {
    if (!isConfigured) return null;
    
    try {
      final url = Uri.parse(
        '$_baseUrl?function=API_USAGE&apikey=$_apiKey'
      );
      
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print('Error fetching API usage: $e');
    }
    
    return null;
  }
}
