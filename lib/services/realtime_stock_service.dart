import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import '../config/api_config.dart';

// Simple StockData class for real-time updates
class RealtimeStockData {
  final String symbol;
  final String name;
  final double price;
  final double change;
  final double changePercent;
  final int volume;
  final double marketCap;
  final String sector;

  RealtimeStockData({
    required this.symbol,
    required this.name,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.volume,
    required this.marketCap,
    required this.sector,
  });
}

class RealtimeStockService {
  static final RealtimeStockService _instance = RealtimeStockService._internal();
  factory RealtimeStockService() => _instance;
  RealtimeStockService._internal();

  WebSocketChannel? _webSocketChannel;
  IO.Socket? _finnhubSocket;
  final Map<String, StreamController<RealtimeStockData>> _stockStreams = {};
  final Map<String, RealtimeStockData> _latestPrices = {};
  Timer? _mockDataTimer;
  bool _isConnected = false;

  // Initialize real-time connection
  Future<void> initialize() async {
    if (_isConnected) return;

    try {
      if (ApiConfig.isFinnhubConfigured) {
        await _connectToFinnhub();
      } else {
        // Fallback to mock real-time data
        _startMockRealTimeData();
      }
      _isConnected = true;
    } catch (e) {
      print('Failed to connect to real-time service: $e');
      _startMockRealTimeData();
      _isConnected = true;
    }
  }

  // Connect to Finnhub WebSocket
  Future<void> _connectToFinnhub() async {
    try {
      _finnhubSocket = IO.io(
        '${ApiConfig.finnhubWebSocketUrl}?token=${ApiConfig.finnhubApiKey}',
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .build(),
      );

      _finnhubSocket!.connect();

      _finnhubSocket!.on('connect', (_) {
        print('Connected to Finnhub WebSocket');
      });

      _finnhubSocket!.on('message', (data) {
        _handleFinnhubMessage(data);
      });

      _finnhubSocket!.on('disconnect', (_) {
        print('Disconnected from Finnhub WebSocket');
        _isConnected = false;
      });

      _finnhubSocket!.on('error', (error) {
        print('Finnhub WebSocket error: $error');
        _startMockRealTimeData();
      });
    } catch (e) {
      print('Error connecting to Finnhub: $e');
      _startMockRealTimeData();
    }
  }

  // Handle incoming Finnhub messages
  void _handleFinnhubMessage(dynamic data) {
    try {
      final Map<String, dynamic> message = json.decode(data.toString());
      if (message['type'] == 'trade') {
        final List<dynamic> trades = message['data'] ?? [];
        for (var trade in trades) {
          final symbol = trade['s'] as String;
          final price = (trade['p'] as num).toDouble();
          final timestamp = trade['t'] as int;

          _updateStockPrice(symbol, price, timestamp);
        }
      }
    } catch (e) {
      print('Error parsing Finnhub message: $e');
    }
  }

  // Subscribe to real-time updates for a symbol
  void subscribeToSymbol(String symbol) {
    if (_finnhubSocket != null && _finnhubSocket!.connected) {
      _finnhubSocket!.emit('subscribe', symbol);
    }
  }

  // Unsubscribe from real-time updates for a symbol
  void unsubscribeFromSymbol(String symbol) {
    if (_finnhubSocket != null && _finnhubSocket!.connected) {
      _finnhubSocket!.emit('unsubscribe', symbol);
    }
  }

  // Get real-time stream for a stock symbol
  Stream<RealtimeStockData> getRealtimeStream(String symbol) {
    if (!_stockStreams.containsKey(symbol)) {
      _stockStreams[symbol] = StreamController<RealtimeStockData>.broadcast();
      subscribeToSymbol(symbol);
    }
    return _stockStreams[symbol]!.stream;
  }

  // Update stock price and notify streams
  void _updateStockPrice(String symbol, double price, int timestamp) {
    final previousData = _latestPrices[symbol];
    final change = previousData != null ? price - previousData.price : 0.0;
    final changePercent = previousData != null && previousData.price > 0 
        ? (change / previousData.price) * 100 
        : 0.0;

    final stockData = RealtimeStockData(
      symbol: symbol,
      name: previousData?.name ?? symbol,
      price: price,
      change: change,
      changePercent: changePercent,
      volume: previousData?.volume ?? 0,
      marketCap: previousData?.marketCap ?? 0,
      sector: previousData?.sector ?? 'Unknown',
    );

    _latestPrices[symbol] = stockData;

    if (_stockStreams.containsKey(symbol)) {
      _stockStreams[symbol]!.add(stockData);
    }
  }

  // Start mock real-time data for testing
  void _startMockRealTimeData() {
    final symbols = ['AAPL', 'GOOGL', 'MSFT', 'AMZN', 'TSLA', 'META', 'NVDA', 'NFLX'];
    final random = Random();

    _mockDataTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      for (String symbol in symbols) {
        if (_stockStreams.containsKey(symbol)) {
          final basePrice = _getBasePriceForSymbol(symbol);
          final variation = (random.nextDouble() - 0.5) * 2; // -1 to +1
          final newPrice = basePrice + (basePrice * variation * 0.02); // ±2% variation
          
          _updateStockPrice(symbol, newPrice, DateTime.now().millisecondsSinceEpoch);
        }
      }
    });
  }

  // Get base price for mock data
  double _getBasePriceForSymbol(String symbol) {
    switch (symbol) {
      case 'AAPL': return 175.0;
      case 'GOOGL': return 140.0;
      case 'MSFT': return 420.0;
      case 'AMZN': return 145.0;
      case 'TSLA': return 250.0;
      case 'META': return 320.0;
      case 'NVDA': return 900.0;
      case 'NFLX': return 450.0;
      default: return 100.0;
    }
  }

  // Get latest price for a symbol
  RealtimeStockData? getLatestPrice(String symbol) {
    return _latestPrices[symbol];
  }

  // Get all tracked symbols
  List<String> getTrackedSymbols() {
    return _latestPrices.keys.toList();
  }

  // Cleanup
  void dispose() {
    _mockDataTimer?.cancel();
    _finnhubSocket?.disconnect();
    _webSocketChannel?.sink.close();
    
    for (var controller in _stockStreams.values) {
      controller.close();
    }
    _stockStreams.clear();
    _latestPrices.clear();
    _isConnected = false;
  }

  // Check connection status
  bool get isConnected => _isConnected;

  // Reconnect if disconnected
  Future<void> reconnect() async {
    if (_isConnected) return;
    
    dispose();
    await initialize();
  }

  // Get market status (simplified)
  String getMarketStatus() {
    final now = DateTime.now();
    final hour = now.hour;
    final minute = now.minute;
    final currentTime = hour * 60 + minute;
    
    // Market hours: 9:30 AM - 4:00 PM EST (simplified)
    const marketOpen = 9 * 60 + 30; // 9:30 AM
    const marketClose = 16 * 60; // 4:00 PM
    
    if (currentTime >= marketOpen && currentTime <= marketClose) {
      return 'OPEN';
    } else if (currentTime < marketOpen) {
      return 'PRE_MARKET';
    } else {
      return 'AFTER_HOURS';
    }
  }

  // Get multiple stocks real-time data
  Stream<Map<String, RealtimeStockData>> getMultipleStocksStream(List<String> symbols) {
    final controller = StreamController<Map<String, RealtimeStockData>>.broadcast();
    final subscriptions = <StreamSubscription>[];

    for (String symbol in symbols) {
      final subscription = getRealtimeStream(symbol).listen((stockData) {
        final currentData = <String, RealtimeStockData>{};
        for (String sym in symbols) {
          if (_latestPrices.containsKey(sym)) {
            currentData[sym] = _latestPrices[sym]!;
          }
        }
        if (currentData.isNotEmpty) {
          controller.add(currentData);
        }
      });
      subscriptions.add(subscription);
    }

    controller.onCancel = () {
      for (var subscription in subscriptions) {
        subscription.cancel();
      }
    };

    return controller.stream;
  }
}
