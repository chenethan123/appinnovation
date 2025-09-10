import 'stock_data.dart';

class CompanySearchResult {
  final String symbol;
  final String name;
  final double price;
  final double change;
  final double changePercent;
  final String sector;

  CompanySearchResult({
    required this.symbol,
    required this.name,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.sector,
  });

  factory CompanySearchResult.fromStockData(StockData stockData) {
    return CompanySearchResult(
      symbol: stockData.symbol,
      name: stockData.name,
      price: stockData.price,
      change: stockData.change,
      changePercent: stockData.changePercent,
      sector: stockData.sector,
    );
  }

  factory CompanySearchResult.fromJson(Map<String, dynamic> json) {
    return CompanySearchResult(
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      change: (json['change'] ?? 0.0).toDouble(),
      changePercent: (json['changePercent'] ?? 0.0).toDouble(),
      sector: json['sector'] ?? '',
    );
  }
}
