class StockData {
  final String symbol;
  final double price;
  final double change;
  final double changePercent;
  final int volume;
  final DateTime timestamp;
  final String? name;
  final double? marketCap;
  final String? sector;

  StockData({
    required this.symbol,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.volume,
    required this.timestamp,
    this.name,
    this.marketCap,
    this.sector,
  });

  factory StockData.fromJson(Map<String, dynamic> json) {
    return StockData(
      symbol: json['symbol'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      change: (json['change'] ?? 0.0).toDouble(),
      changePercent: (json['changePercent'] ?? 0.0).toDouble(),
      volume: json['volume'] ?? 0,
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
      name: json['name'],
      marketCap: json['marketCap']?.toDouble(),
      sector: json['sector'],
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
      'name': name,
      'marketCap': marketCap,
      'sector': sector,
    };
  }
}
