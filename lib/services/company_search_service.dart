import 'dart:async';
import '../services/real_stock_service.dart';
import '../models/stock_data.dart';

class CompanySearchResult {
  final String symbol;
  final String name;
  final String sector;
  final double currentPrice;
  final double change;
  final double changePercent;

  CompanySearchResult({
    required this.symbol,
    required this.name,
    required this.sector,
    required this.currentPrice,
    required this.change,
    required this.changePercent,
  });

  factory CompanySearchResult.fromStockData(StockData stockData) {
    return CompanySearchResult(
      symbol: stockData.symbol,
      name: stockData.name ?? '',
      sector: stockData.sector ?? '',
      currentPrice: stockData.price,
      change: stockData.change,
      changePercent: stockData.changePercent,
    );
  }
}

class CompanySearchService {
  static final RealStockService _stockService = RealStockService();

  static Future<List<CompanySearchResult>> searchCompanies(String query) async {
    if (query.isEmpty) return [];
    
    try {
      final stockDataList = await RealStockService.searchStocks(query);
      List<CompanySearchResult> companies = [];
      
      for (var stockData in stockDataList) {
        // Get current price data for each stock
        final currentData = await RealStockService.getStockData(stockData.symbol);
        if (currentData != null) {
          companies.add(CompanySearchResult.fromStockData(currentData));
        } else {
          companies.add(CompanySearchResult.fromStockData(stockData));
        }
      }
      
      return companies;
    } catch (e) {
      print('Company search error: $e');
      return [];
    }
  }

  static Future<CompanySearchResult?> getCompanyBySymbol(String symbol) async {
    try {
      final stockData = await RealStockService.getStockData(symbol);
      if (stockData != null) {
        return CompanySearchResult.fromStockData(stockData);
      }
    } catch (e) {
      print('Company lookup error: $e');
    }
    return null;
  }

  static Future<double> getCurrentPrice(String symbol) async {
    try {
      final stockData = await RealStockService.getStockData(symbol);
      return stockData?.price ?? 0.0;
    } catch (e) {
      print('Price lookup error: $e');
      return 0.0;
    }
  }

  static Stream<CompanySearchResult> getCompanyStream(String symbol) {
    return RealStockService.getStockStream(symbol).map((stockData) => CompanySearchResult.fromStockData(stockData));
  }
}
