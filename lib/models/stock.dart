class StockModel {
  final String symbol;
  final String name;
  final double currentPrice;
  final double changePercent;
  final double changeAmount;
  final String sector;
  final double marketCap;
  final double volume;

  StockModel({
    required this.symbol,
    required this.name,
    required this.currentPrice,
    required this.changePercent,
    required this.changeAmount,
    required this.sector,
    required this.marketCap,
    required this.volume,
  });

  bool get isPositive => changePercent >= 0;

  factory StockModel.fromJson(Map<String, dynamic> json) {
    return StockModel(
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      currentPrice: (json['currentPrice'] ?? 0).toDouble(),
      changePercent: (json['changePercent'] ?? 0).toDouble(),
      changeAmount: (json['changeAmount'] ?? 0).toDouble(),
      sector: json['sector'] ?? '',
      marketCap: (json['marketCap'] ?? 0).toDouble(),
      volume: (json['volume'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'currentPrice': currentPrice,
      'changePercent': changePercent,
      'changeAmount': changeAmount,
      'sector': sector,
      'marketCap': marketCap,
      'volume': volume,
    };
  }
}

class AIAnalysis {
  final String eventTitle;
  final String description;
  final String stockSymbol;
  final double predictedImpact;
  final String reasoning;
  final DateTime timestamp;
  final String confidence;

  AIAnalysis({
    required this.eventTitle,
    required this.description,
    required this.stockSymbol,
    required this.predictedImpact,
    required this.reasoning,
    required this.timestamp,
    required this.confidence,
  });

  bool get isPositiveImpact => predictedImpact >= 0;
}

class NewsEvent {
  final String id;
  final String title;
  final String description;
  final DateTime publishedAt;
  final String category;
  final List<String> affectedStocks;
  final AIAnalysis? aiAnalysis;

  NewsEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.publishedAt,
    required this.category,
    required this.affectedStocks,
    this.aiAnalysis,
  });
}
