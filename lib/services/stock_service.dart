import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock.dart';

class StockService {
  // In a real app, you'd use actual APIs like Alpha Vantage, Yahoo Finance, etc.
  // For demo purposes, we'll use mock data
  
  static Future<List<StockModel>> getTrendingStocks() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    return [
      StockModel(
        symbol: 'AAPL',
        name: 'Apple Inc.',
        currentPrice: 227.52,
        changePercent: -2.1,
        changeAmount: -4.88,
        sector: 'Technology',
        marketCap: 3500000000000,
        volume: 45678900,
      ),
      StockModel(
        symbol: 'TSLA',
        name: 'Tesla, Inc.',
        currentPrice: 238.59,
        changePercent: 3.4,
        changeAmount: 7.85,
        sector: 'Automotive',
        marketCap: 760000000000,
        volume: 78901234,
      ),
      StockModel(
        symbol: 'NVDA',
        name: 'NVIDIA Corporation',
        currentPrice: 125.61,
        changePercent: -1.2,
        changeAmount: -1.53,
        sector: 'Technology',
        marketCap: 3100000000000,
        volume: 123456789,
      ),
      StockModel(
        symbol: 'MSFT',
        name: 'Microsoft Corporation',
        currentPrice: 415.26,
        changePercent: 0.8,
        changeAmount: 3.29,
        sector: 'Technology',
        marketCap: 3100000000000,
        volume: 34567890,
      ),
    ];
  }

  static Future<StockModel?> getStockBySymbol(String symbol) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final stocks = await getTrendingStocks();
    try {
      return stocks.firstWhere((stock) => stock.symbol == symbol.toUpperCase());
    } catch (e) {
      return null;
    }
  }

  static Future<List<AIAnalysis>> getAIAnalysis() async {
    await Future.delayed(const Duration(milliseconds: 700));
    
    return [
      AIAnalysis(
        eventTitle: 'Trump Tariff Implementation',
        description: 'New 25% tariffs on Chinese technology imports',
        stockSymbol: 'AAPL',
        predictedImpact: -3.2,
        reasoning: 'Apple relies heavily on Chinese manufacturing. Increased component costs will pressure margins.',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        confidence: 'High',
      ),
      AIAnalysis(
        eventTitle: 'Federal Reserve Rate Decision',
        description: 'Expected 0.25% interest rate cut next month',
        stockSymbol: 'TSLA',
        predictedImpact: 2.1,
        reasoning: 'Lower rates benefit growth stocks and reduce financing costs for Tesla\'s expansion.',
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        confidence: 'Medium',
      ),
      AIAnalysis(
        eventTitle: 'AI Regulation Proposal',
        description: 'New AI safety and oversight legislation introduced',
        stockSymbol: 'NVDA',
        predictedImpact: -1.8,
        reasoning: 'Increased compliance costs and potential restrictions on AI chip exports.',
        timestamp: DateTime.now().subtract(const Duration(hours: 6)),
        confidence: 'Medium',
      ),
    ];
  }
}
