class Position {
  final String symbol;
  final String name;
  final int shares;
  final double averagePrice;
  final double currentPrice;
  final double totalValue;
  final double gainLoss;
  final double gainLossPercent;

  Position({
    required this.symbol,
    required this.name,
    required this.shares,
    required this.averagePrice,
    required this.currentPrice,
    required this.totalValue,
    required this.gainLoss,
    required this.gainLossPercent,
  });

  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      shares: json['shares'] ?? 0,
      averagePrice: (json['averagePrice'] ?? 0.0).toDouble(),
      currentPrice: (json['currentPrice'] ?? 0.0).toDouble(),
      totalValue: (json['totalValue'] ?? 0.0).toDouble(),
      gainLoss: (json['gainLoss'] ?? 0.0).toDouble(),
      gainLossPercent: (json['gainLossPercent'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'shares': shares,
      'averagePrice': averagePrice,
      'currentPrice': currentPrice,
      'totalValue': totalValue,
      'gainLoss': gainLoss,
      'gainLossPercent': gainLossPercent,
    };
  }
}
