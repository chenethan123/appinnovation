import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/stock_data.dart';
import 'realtime_stock_service.dart';

class RealStockService {
  static final Dio _dio = Dio();
  static final RealtimeStockService _realtimeService = RealtimeStockService();
  static final Map<String, StreamController<StockData>> _stockStreams = {};
  static final Map<String, Timer> _updateTimers = {};
  
  // Initialize real-time service
  static Future<void> initialize() async {
    await _realtimeService.initialize();
  }
  
  // Free tier Alpha Vantage allows 5 calls per minute, 500 per day
  // For demo purposes, we'll use a mix of real API calls and fallback data

  // Get real-time stream for a stock
  static Stream<StockData> getRealtimeStream(String symbol) {
    return _realtimeService.getRealtimeStream(symbol).map((realtimeData) => 
      StockData(
        symbol: realtimeData.symbol,
        name: realtimeData.name,
        price: realtimeData.price,
        change: realtimeData.change,
        changePercent: realtimeData.changePercent,
        volume: realtimeData.volume,
        marketCap: realtimeData.marketCap,
        sector: realtimeData.sector,
      )
    );
  }

  // Get latest real-time price
  static StockData? getLatestPrice(String symbol) {
    final realtimeData = _realtimeService.getLatestPrice(symbol);
    if (realtimeData == null) return null;
    
    return StockData(
      symbol: realtimeData.symbol,
      name: realtimeData.name,
      price: realtimeData.price,
      change: realtimeData.change,
      changePercent: realtimeData.changePercent,
      volume: realtimeData.volume,
      marketCap: realtimeData.marketCap,
      sector: realtimeData.sector,
    );
  }

  // Get market status
  static String getMarketStatus() {
    return _realtimeService.getMarketStatus();
  }

  static Future<List<StockData>> searchStocks(String query) async {
    if (query.isEmpty) return [];

    try {
      // Use Alpha Vantage symbol search if API key is configured
      if (ApiConfig.isAlphaVantageConfigured) {
        final response = await _dio.get(
          ApiConfig.alphaVantageBaseUrl,
          queryParameters: {
            'function': 'SYMBOL_SEARCH',
            'keywords': query,
            'apikey': ApiConfig.alphaVantageApiKey,
          },
        );

        if (response.data['bestMatches'] != null) {
          List<StockData> stocks = [];
          for (var match in response.data['bestMatches']) {
            stocks.add(StockData(
              symbol: match['1. symbol'] ?? '',
              name: match['2. name'] ?? '',
              price: 0.0, // Will be fetched separately
              change: 0.0,
              changePercent: 0.0,
              volume: 0,
              marketCap: 0.0,
              sector: match['4. type'] ?? '',
            ));
          }
          return stocks.take(20).toList();
        }
      }
    } catch (e) {
      print('API Error: $e');
      // Fallback to expanded mock data if API fails
      return _getMockSearchResults(query);
    }

    return _getMockSearchResults(query);
  }

  static Future<StockData?> getStockData(String symbol) async {
    try {
      // Try Alpha Vantage first if API key is configured
      if (ApiConfig.isAlphaVantageConfigured) {
        final response = await _dio.get(
          ApiConfig.alphaVantageBaseUrl,
          queryParameters: {
            'function': 'GLOBAL_QUOTE',
            'symbol': symbol,
            'apikey': ApiConfig.alphaVantageApiKey,
          },
        );

        if (response.data['Global Quote'] != null) {
          var quote = response.data['Global Quote'];
          return StockData(
            symbol: symbol,
            name: symbol, // API doesn't return company name in quote
            price: double.tryParse(quote['05. price'] ?? '0') ?? 0.0,
            change: double.tryParse(quote['09. change'] ?? '0') ?? 0.0,
            changePercent: double.tryParse(quote['10. change percent']?.replaceAll('%', '') ?? '0') ?? 0.0,
            volume: int.tryParse(quote['06. volume'] ?? '0') ?? 0,
            marketCap: 0.0, // Not provided in this endpoint
            sector: '',
          );
        }
      }
    } catch (e) {
      print('Stock API Error: $e');
    }

    // Fallback to mock data with realistic prices
    return _getMockStockData(symbol);
  }

  static Stream<StockData> getStockStream(String symbol) {
    if (!_stockStreams.containsKey(symbol)) {
      _stockStreams[symbol] = StreamController<StockData>.broadcast();
      _startStockUpdates(symbol);
    }
    return _stockStreams[symbol]!.stream;
  }

  static void _startStockUpdates(String symbol) {
    // Update every 30 seconds (respecting API rate limits)
    _updateTimers[symbol] = Timer.periodic(const Duration(seconds: 30), (timer) async {
      final stockData = await getStockData(symbol);
      if (stockData != null && _stockStreams.containsKey(symbol)) {
        _stockStreams[symbol]!.add(stockData);
      }
    });

    // Get initial data
    getStockData(symbol).then((stockData) {
      if (stockData != null && _stockStreams.containsKey(symbol)) {
        _stockStreams[symbol]!.add(stockData);
      }
    });
  }

  static void dispose() {
    for (var controller in _stockStreams.values) {
      controller.close();
    }
    for (var timer in _updateTimers.values) {
      timer.cancel();
    }
    _stockStreams.clear();
    _updateTimers.clear();
  }

  // Enhanced mock data for when API is unavailable or rate limited
  static List<StockData> _getMockSearchResults(String query) {
    final allStocks = [
      StockData(symbol: 'AAPL', name: 'Apple Inc.', price: 189.50, change: 2.30, changePercent: 1.23, volume: 45000000, marketCap: 2950000000000, sector: 'Technology'),
      StockData(symbol: 'MSFT', name: 'Microsoft Corporation', price: 415.20, change: -1.80, changePercent: -0.43, volume: 22000000, marketCap: 3080000000000, sector: 'Technology'),
      StockData(symbol: 'GOOGL', name: 'Alphabet Inc.', price: 138.40, change: 0.90, changePercent: 0.65, volume: 28000000, marketCap: 1750000000000, sector: 'Technology'),
      StockData(symbol: 'AMZN', name: 'Amazon.com Inc.', price: 145.80, change: 3.20, changePercent: 2.24, volume: 35000000, marketCap: 1510000000000, sector: 'Consumer Discretionary'),
      StockData(symbol: 'TSLA', name: 'Tesla Inc.', price: 248.50, change: -5.60, changePercent: -2.20, volume: 78000000, marketCap: 790000000000, sector: 'Automotive'),
      StockData(symbol: 'NVDA', name: 'NVIDIA Corporation', price: 125.30, change: 4.70, changePercent: 3.90, volume: 42000000, marketCap: 3100000000000, sector: 'Technology'),
      StockData(symbol: 'META', name: 'Meta Platforms Inc.', price: 512.80, change: 8.90, changePercent: 1.77, volume: 18000000, marketCap: 1300000000000, sector: 'Technology'),
      StockData(symbol: 'JPM', name: 'JPMorgan Chase & Co.', price: 198.70, change: 1.20, changePercent: 0.61, volume: 12000000, marketCap: 580000000000, sector: 'Financial Services'),
      StockData(symbol: 'V', name: 'Visa Inc.', price: 285.40, change: 2.10, changePercent: 0.74, volume: 8000000, marketCap: 600000000000, sector: 'Financial Services'),
      StockData(symbol: 'JNJ', name: 'Johnson & Johnson', price: 162.30, change: -0.50, changePercent: -0.31, volume: 6000000, marketCap: 420000000000, sector: 'Healthcare'),
      StockData(symbol: 'WMT', name: 'Walmart Inc.', price: 165.90, change: 0.80, changePercent: 0.48, volume: 9000000, marketCap: 540000000000, sector: 'Consumer Staples'),
      StockData(symbol: 'PG', name: 'Procter & Gamble Co.', price: 158.20, change: -0.30, changePercent: -0.19, volume: 4000000, marketCap: 370000000000, sector: 'Consumer Staples'),
      StockData(symbol: 'UNH', name: 'UnitedHealth Group Inc.', price: 578.90, change: 5.40, changePercent: 0.94, volume: 3000000, marketCap: 540000000000, sector: 'Healthcare'),
      StockData(symbol: 'HD', name: 'Home Depot Inc.', price: 385.60, change: 2.80, changePercent: 0.73, volume: 5000000, marketCap: 390000000000, sector: 'Consumer Discretionary'),
      StockData(symbol: 'BAC', name: 'Bank of America Corp.', price: 40.50, change: 0.25, changePercent: 0.62, volume: 45000000, marketCap: 320000000000, sector: 'Financial Services'),
      StockData(symbol: 'XOM', name: 'Exxon Mobil Corporation', price: 118.30, change: 1.90, changePercent: 1.63, volume: 15000000, marketCap: 480000000000, sector: 'Energy'),
      StockData(symbol: 'CVX', name: 'Chevron Corporation', price: 158.70, change: 2.40, changePercent: 1.53, volume: 8000000, marketCap: 290000000000, sector: 'Energy'),
      StockData(symbol: 'LLY', name: 'Eli Lilly and Company', price: 798.20, change: 12.50, changePercent: 1.59, volume: 2500000, marketCap: 760000000000, sector: 'Healthcare'),
      StockData(symbol: 'AVGO', name: 'Broadcom Inc.', price: 1685.40, change: 28.90, changePercent: 1.74, volume: 1800000, marketCap: 780000000000, sector: 'Technology'),
      StockData(symbol: 'COST', name: 'Costco Wholesale Corporation', price: 895.60, change: 4.30, changePercent: 0.48, volume: 1200000, marketCap: 400000000000, sector: 'Consumer Staples'),
    ];

    return allStocks
        .where((stock) => 
            stock.symbol.toLowerCase().contains(query.toLowerCase()) ||
            stock.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // Get historical data for charts
  static Future<List<Map<String, dynamic>>> getHistoricalData(String symbol, String timeframe) async {
    if (ApiConfig.alphaVantageApiKey.isEmpty) {
      return _generateMockHistoricalData(timeframe);
    }

    try {
      String function;
      switch (timeframe) {
        case '1D':
          function = 'TIME_SERIES_INTRADAY';
          break;
        case '1W':
        case '1M':
        case '3M':
          function = 'TIME_SERIES_DAILY';
          break;
        case '1Y':
          function = 'TIME_SERIES_WEEKLY';
          break;
        case '5Y':
          function = 'TIME_SERIES_MONTHLY';
          break;
        default:
          function = 'TIME_SERIES_DAILY';
      }

      Map<String, dynamic> queryParams = {
        'function': function,
        'symbol': symbol,
        'apikey': ApiConfig.alphaVantageApiKey,
      };

      if (timeframe == '1D') {
        queryParams['interval'] = '5min';
        queryParams['outputsize'] = 'compact';
      }

      final response = await _dio.get(
        '${ApiConfig.alphaVantageBaseUrl}/query',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        
        // Handle different time series formats
        Map<String, dynamic>? timeSeries;
        if (timeframe == '1D') {
          timeSeries = data['Time Series (5min)'];
        } else if (timeframe == '1W' || timeframe == '1M' || timeframe == '3M') {
          timeSeries = data['Time Series (Daily)'];
        } else if (timeframe == '1Y') {
          timeSeries = data['Weekly Time Series'];
        } else if (timeframe == '5Y') {
          timeSeries = data['Monthly Time Series'];
        }

        if (timeSeries != null) {
          List<Map<String, dynamic>> historicalData = [];
          
          // Convert to our format and limit data points based on timeframe
          final entries = timeSeries.entries.toList();
          int maxPoints = _getMaxDataPoints(timeframe);
          
          for (int i = 0; i < entries.length && i < maxPoints; i++) {
            final entry = entries[i];
            final priceData = entry.value;
            
            historicalData.add({
              'date': entry.key,
              'price': double.tryParse(priceData['4. close']) ?? 0.0,
              'open': double.tryParse(priceData['1. open']) ?? 0.0,
              'high': double.tryParse(priceData['2. high']) ?? 0.0,
              'low': double.tryParse(priceData['3. low']) ?? 0.0,
              'volume': int.tryParse(priceData['5. volume']) ?? 0,
            });
          }
          
          // Reverse to get chronological order (oldest first)
          return historicalData.reversed.toList();
        }
      }
    } catch (e) {
      print('Historical data error: $e');
    }
    
    // Fallback to mock data
    return _generateMockHistoricalData(timeframe);
  }

  static int _getMaxDataPoints(String timeframe) {
    switch (timeframe) {
      case '1D':
        return 78; // 5-min intervals for 1 day (6.5 hours * 12)
      case '1W':
        return 7; // 7 days
      case '1M':
        return 30; // 30 days
      case '3M':
        return 90; // 90 days
      case '1Y':
        return 52; // 52 weeks
      case '5Y':
        return 60; // 60 months
      default:
        return 30;
    }
  }

  static List<Map<String, dynamic>> _generateMockHistoricalData(String timeframe) {
    final random = Random();
    final now = DateTime.now();
    final basePrice = 150.0 + random.nextDouble() * 100;
    List<Map<String, dynamic>> data = [];
    
    int days = _getDaysForTimeframe(timeframe);
    int dataPoints = _getMaxDataPoints(timeframe);
    
    for (int i = 0; i < dataPoints; i++) {
      final date = now.subtract(Duration(days: (days * (dataPoints - i - 1) / dataPoints).round()));
      final price = basePrice + (random.nextDouble() - 0.5) * 20 + (i * 0.1);
      final dayChange = (random.nextDouble() - 0.5) * 5;
      
      data.add({
        'date': date.toIso8601String(),
        'price': price + dayChange,
        'open': price,
        'high': price + random.nextDouble() * 3,
        'low': price - random.nextDouble() * 3,
        'volume': 1000000 + random.nextInt(5000000),
      });
    }
    
    return data;
  }

  static int _getDaysForTimeframe(String timeframe) {
    switch (timeframe) {
      case '1D':
        return 1;
      case '1W':
        return 7;
      case '1M':
        return 30;
      case '3M':
        return 90;
      case '1Y':
        return 365;
      case '5Y':
        return 1825;
      default:
        return 30;
    }
  }

  static StockData? _getMockStockData(String symbol) {
    final mockData = _getMockSearchResults('');
    return mockData.firstWhere(
      (stock) => stock.symbol == symbol,
      orElse: () => StockData(
        symbol: symbol,
        name: symbol,
        price: 100.0 + (symbol.hashCode % 500),
        change: (symbol.hashCode % 20) - 10.0,
        changePercent: ((symbol.hashCode % 20) - 10.0) / 100,
        volume: 1000000 + (symbol.hashCode % 50000000),
        marketCap: 10000000000.0,
        sector: 'Unknown',
      ),
    );
  }
}
