import 'package:flutter/material.dart';
import 'dart:async';
import '../services/real_stock_service.dart';
import '../models/stock_data.dart';
import '../services/realtime_stock_service.dart';

class RealtimePriceWidget extends StatefulWidget {
  final String symbol;
  final TextStyle? priceStyle;
  final TextStyle? changeStyle;
  final bool showSymbol;

  const RealtimePriceWidget({
    super.key,
    required this.symbol,
    this.priceStyle,
    this.changeStyle,
    this.showSymbol = true,
  });

  @override
  State<RealtimePriceWidget> createState() => _RealtimePriceWidgetState();
}

class _RealtimePriceWidgetState extends State<RealtimePriceWidget> {
  StreamSubscription<StockData>? _subscription;
  StockData? _currentData;

  @override
  void initState() {
    super.initState();
    _subscribeToRealtime();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _subscribeToRealtime() {
    _subscription = RealStockService.getRealtimeStream(widget.symbol).listen(
      (stockData) {
        if (mounted) {
          setState(() {
            _currentData = stockData;
          });
        }
      },
      onError: (error) {
        print('Real-time price error for ${widget.symbol}: $error');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentData == null) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    final isPositive = _currentData!.change >= 0;
    final changeColor = isPositive ? Colors.green : Colors.red;
    final changeIcon = isPositive ? Icons.trending_up : Icons.trending_down;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showSymbol) ...[
          Text(
            widget.symbol,
            style: widget.priceStyle ?? const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          '\$${_currentData!.price.toStringAsFixed(2)}',
          style: widget.priceStyle ?? const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          changeIcon,
          color: changeColor,
          size: 16,
        ),
        const SizedBox(width: 4),
        Text(
          '${isPositive ? '+' : ''}${_currentData!.changePercent.toStringAsFixed(2)}%',
          style: widget.changeStyle ?? TextStyle(
            color: changeColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// Market status indicator widget
class MarketStatusWidget extends StatelessWidget {
  const MarketStatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final status = RealStockService.getMarketStatus();
    Color statusColor;
    IconData statusIcon;
    
    switch (status) {
      case 'OPEN':
        statusColor = Colors.green;
        statusIcon = Icons.circle;
        break;
      case 'PRE_MARKET':
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
        break;
      case 'AFTER_HOURS':
        statusColor = Colors.red;
        statusIcon = Icons.nightlight_round;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help_outline;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          statusIcon,
          color: statusColor,
          size: 12,
        ),
        const SizedBox(width: 4),
        Text(
          status.replaceAll('_', ' '),
          style: TextStyle(
            color: statusColor,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
