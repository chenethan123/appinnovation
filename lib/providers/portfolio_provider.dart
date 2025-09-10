import 'package:flutter/foundation.dart';

class Position {
  final String symbol;
  final String name;
  final int shares;
  final double avgPrice;
  final double currentPrice;

  Position({
    required this.symbol,
    required this.name,
    required this.shares,
    required this.avgPrice,
    required this.currentPrice,
  });

  double get totalValue => shares * currentPrice;
  double get totalCost => shares * avgPrice;
  double get gainLoss => totalValue - totalCost;
  double get gainLossPercent => ((currentPrice - avgPrice) / avgPrice) * 100;
}

class PortfolioProvider with ChangeNotifier {
  double _balance = 10000.0; // Starting with $10,000 fake money
  double _initialBalance = 10000.0; // Track initial balance for reset
  final List<Position> _positions = [];
  final List<Position> _watchlist = [];

  double get balance => _balance;
  double get initialBalance => _initialBalance;
  List<Position> get positions => List.unmodifiable(_positions);
  List<Position> get watchlist => List.unmodifiable(_watchlist);

  double get totalPortfolioValue {
    double positionsValue = _positions.fold(0, (sum, position) => sum + position.totalValue);
    return _balance + positionsValue;
  }

  double get totalGainLoss {
    return _positions.fold(0, (sum, position) => sum + position.gainLoss);
  }

  double get totalGainLossPercent {
    double totalCost = _positions.fold(0, (sum, position) => sum + position.totalCost);
    if (totalCost == 0) return 0;
    return (totalGainLoss / totalCost) * 100;
  }

  void buyStock(String symbol, String name, int shares, double price) {
    double cost = shares * price;
    if (cost > _balance) return; // Not enough funds

    _balance -= cost;
    
    // Check if we already own this stock
    int existingIndex = _positions.indexWhere((p) => p.symbol == symbol);
    if (existingIndex != -1) {
      // Update existing position
      Position existing = _positions[existingIndex];
      int newShares = existing.shares + shares;
      double newAvgPrice = ((existing.shares * existing.avgPrice) + cost) / newShares;
      
      _positions[existingIndex] = Position(
        symbol: symbol,
        name: name,
        shares: newShares,
        avgPrice: newAvgPrice,
        currentPrice: price,
      );
    } else {
      // Add new position
      _positions.add(Position(
        symbol: symbol,
        name: name,
        shares: shares,
        avgPrice: price,
        currentPrice: price,
      ));
    }
    
    notifyListeners();
  }

  void sellStock(String symbol, int shares, double price) {
    int positionIndex = _positions.indexWhere((p) => p.symbol == symbol);
    if (positionIndex == -1) return; // Don't own this stock

    Position position = _positions[positionIndex];
    if (shares > position.shares) return; // Can't sell more than we own

    _balance += shares * price;

    if (shares == position.shares) {
      // Sell all shares
      _positions.removeAt(positionIndex);
    } else {
      // Sell partial shares
      _positions[positionIndex] = Position(
        symbol: position.symbol,
        name: position.name,
        shares: position.shares - shares,
        avgPrice: position.avgPrice,
        currentPrice: price,
      );
    }

    notifyListeners();
  }

  void addToWatchlist(Position position) {
    if (!_watchlist.any((s) => s.symbol == position.symbol)) {
      _watchlist.add(position);
      notifyListeners();
    }
  }

  void removeFromWatchlist(String symbol) {
    _watchlist.removeWhere((s) => s.symbol == symbol);
    notifyListeners();
  }

  void updateStockPrices(Map<String, double> newPrices) {
    // Update positions with new prices
    for (int i = 0; i < _positions.length; i++) {
      String symbol = _positions[i].symbol;
      if (newPrices.containsKey(symbol)) {
        _positions[i] = Position(
          symbol: _positions[i].symbol,
          name: _positions[i].name,
          shares: _positions[i].shares,
          avgPrice: _positions[i].avgPrice,
          currentPrice: newPrices[symbol]!,
        );
      }
    }
    notifyListeners();
  }

  void setInitialBalance(double newBalance) {
    _initialBalance = newBalance;
    _balance = newBalance;
    _positions.clear();
    _watchlist.clear();
    notifyListeners();
  }

  void resetPortfolio() {
    _balance = _initialBalance;
    _positions.clear();
    _watchlist.clear();
    notifyListeners();
  }
}
