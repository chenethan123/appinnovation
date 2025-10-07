import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:async';
import '../services/real_stock_service.dart';
import '../models/stock_data.dart';

class MarketSimulatorScreen extends StatefulWidget {
  const MarketSimulatorScreen({super.key});

  @override
  State<MarketSimulatorScreen> createState() => _MarketSimulatorScreenState();
}

class _MarketSimulatorScreenState extends State<MarketSimulatorScreen> {
  double _tariffLevel = 0.0; // 0-25%
  double _fedRate = 5.25; // 0-10%
  double _inflationRate = 3.2; // 0-10%
  double _geopoliticalTension = 2.0; // 0-5 scale
  double _aiRegulation = 1.0; // 0-5 scale

  Map<String, double> _stockPredictions = {
    'AAPL': 0.0,
    'TSLA': 0.0,
    'NVDA': 0.0,
    'MSFT': 0.0,
    'JPM': 0.0,
    'XOM': 0.0,
  };

  Map<String, StockData> _realTimeData = {};
  final RealStockService _stockService = RealStockService();
  final Map<String, StreamSubscription> _stockSubscriptions = {};

  @override
  void initState() {
    super.initState();
    _calculatePredictions();
    _initializeRealTimeData();
  }

  @override
  void dispose() {
    for (var subscription in _stockSubscriptions.values) {
      subscription.cancel();
    }
    RealStockService.dispose();
    super.dispose();
  }

  void _initializeRealTimeData() {
    final symbols = ['AAPL', 'TSLA', 'NVDA', 'MSFT', 'JPM', 'XOM'];
    
    for (String symbol in symbols) {
      _stockSubscriptions[symbol] = RealStockService.getStockStream(symbol).listen((stockData) {
        setState(() {
          _realTimeData[symbol] = stockData;
        });
      });
    }
  }

  void _calculatePredictions() {
    setState(() {
      // Apple - heavily affected by tariffs and AI regulation
      _stockPredictions['AAPL'] = 
        (-_tariffLevel * 0.15) + // Tariffs hurt (supply chain)
        ((_fedRate - 5.0) * -0.8) + // Lower rates help growth
        (-_inflationRate * 0.3) + // Inflation hurts tech
        (-_geopoliticalTension * 0.5) + // Tension hurts global companies
        (-_aiRegulation * 0.2); // AI regulation minimal impact

      // Tesla - benefits from lower rates, hurt by geopolitical issues
      _stockPredictions['TSLA'] = 
        (-_tariffLevel * 0.05) + // Less tariff exposure
        ((_fedRate - 5.0) * -1.2) + // Very sensitive to rates
        (-_inflationRate * 0.4) + // Inflation hurts growth stocks
        (-_geopoliticalTension * 0.8) + // Global expansion affected
        (-_aiRegulation * 0.1); // Minimal AI regulation impact

      // NVIDIA - heavily impacted by AI regulation and geopolitics
      _stockPredictions['NVDA'] = 
        (-_tariffLevel * 0.1) + // Some tariff exposure
        ((_fedRate - 5.0) * -0.9) + // Rate sensitive
        (-_inflationRate * 0.5) + // Tech hurt by inflation
        (-_geopoliticalTension * 1.2) + // China chip restrictions
        (-_aiRegulation * 1.5); // Heavy AI regulation impact

      // Microsoft - more stable, less affected
      _stockPredictions['MSFT'] = 
        (-_tariffLevel * 0.03) + // Minimal tariff impact
        ((_fedRate - 5.0) * -0.4) + // Less rate sensitive
        (-_inflationRate * 0.2) + // Enterprise software resilient
        (-_geopoliticalTension * 0.3) + // Cloud business global but stable
        (-_aiRegulation * 0.4); // Some AI regulation impact

      // JPMorgan - benefits from higher rates
      _stockPredictions['JPM'] = 
        (_tariffLevel * 0.02) + // Slight benefit from domestic focus
        ((_fedRate - 5.0) * 1.5) + // Banks love higher rates
        (_inflationRate * 0.1) + // Slight inflation benefit
        (-_geopoliticalTension * 0.2) + // Minimal geopolitical impact
        (_aiRegulation * 0.05); // Minimal AI impact

      // ExxonMobil - benefits from geopolitical tension and inflation
      _stockPredictions['XOM'] = 
        (_tariffLevel * 0.01) + // Minimal tariff impact
        ((_fedRate - 5.0) * -0.2) + // Slight rate sensitivity
        (_inflationRate * 0.8) + // Energy benefits from inflation
        (_geopoliticalTension * 1.0) + // Geopolitical tension raises oil prices
        (_aiRegulation * 0.0); // No AI regulation impact
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market Simulator'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interactive Market Predictor',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Adjust political and economic factors to see AI predictions for stock performance',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Control Sliders
            _buildSliderCard(
              'Tariff Levels',
              'Current: ${_tariffLevel.toStringAsFixed(1)}%',
              _tariffLevel,
              0.0,
              25.0,
              (value) {
                setState(() {
                  _tariffLevel = value;
                  _calculatePredictions();
                });
              },
              Icons.import_export,
              'Higher tariffs increase costs for companies with global supply chains',
            ),

            _buildSliderCard(
              'Federal Reserve Rate',
              'Current: ${_fedRate.toStringAsFixed(2)}%',
              _fedRate,
              0.0,
              10.0,
              (value) {
                setState(() {
                  _fedRate = value;
                  _calculatePredictions();
                });
              },
              Icons.account_balance,
              'Lower rates benefit growth stocks, higher rates benefit banks',
            ),

            _buildSliderCard(
              'Inflation Rate',
              'Current: ${_inflationRate.toStringAsFixed(1)}%',
              _inflationRate,
              0.0,
              10.0,
              (value) {
                setState(() {
                  _inflationRate = value;
                  _calculatePredictions();
                });
              },
              Icons.trending_up,
              'Higher inflation benefits commodities/energy, hurts tech/growth',
            ),

            _buildSliderCard(
              'Geopolitical Tension',
              'Level: ${_geopoliticalTension.toStringAsFixed(1)}/5',
              _geopoliticalTension,
              0.0,
              5.0,
              (value) {
                setState(() {
                  _geopoliticalTension = value;
                  _calculatePredictions();
                });
              },
              Icons.public,
              'Higher tension affects global companies and increases oil prices',
            ),

            _buildSliderCard(
              'AI Regulation Strictness',
              'Level: ${_aiRegulation.toStringAsFixed(1)}/5',
              _aiRegulation,
              0.0,
              5.0,
              (value) {
                setState(() {
                  _aiRegulation = value;
                  _calculatePredictions();
                });
              },
              Icons.psychology,
              'Stricter AI regulation affects tech companies developing AI',
            ),

            const SizedBox(height: 20),

            // Predictions Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Stock Predictions',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 300,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 10,
                          minY: -10,
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  return Text('${value.toInt()}%');
                                },
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final stocks = ['AAPL', 'TSLA', 'NVDA', 'MSFT', 'JPM', 'XOM'];
                                  if (value.toInt() < stocks.length) {
                                    return Text(stocks[value.toInt()]);
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: true),
                          barGroups: _stockPredictions.entries.map((entry) {
                            int index = _stockPredictions.keys.toList().indexOf(entry.key);
                            bool isPositive = entry.value >= 0;
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: entry.value,
                                  color: isPositive ? Colors.green : Colors.red,
                                  width: 20,
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Detailed Predictions
            Text(
              'Detailed Predictions',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ..._stockPredictions.entries.map((entry) => _buildPredictionCard(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderCard(
    String title,
    String currentValue,
    double value,
    double min,
    double max,
    Function(double) onChanged,
    IconData icon,
    String description,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  currentValue,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: ((max - min) * 4).round(),
              onChanged: onChanged,
            ),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPredictionCard(String symbol, double prediction) {
    bool isPositive = prediction >= 0;
    String companyName = _getCompanyName(symbol);
    StockData? realTimeData = _realTimeData[symbol];
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPositive ? Colors.green : Colors.red,
          child: Text(
            symbol.substring(0, 2),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                companyName,
                style: const TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (realTimeData != null)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '\$${realTimeData.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${realTimeData.change >= 0 ? '+' : ''}${realTimeData.change.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: realTimeData.change >= 0 ? Colors.green : Colors.red,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
          ],
        ),
        subtitle: Text(
          _getImpactReason(symbol),
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
        trailing: SizedBox(
          width: 60,
          child: Text(
            '${isPositive ? '+' : ''}${prediction.toStringAsFixed(1)}%',
            style: TextStyle(
              color: isPositive ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  String _getCompanyName(String symbol) {
    Map<String, String> names = {
      'AAPL': 'Apple Inc.',
      'TSLA': 'Tesla Inc.',
      'NVDA': 'NVIDIA Corp.',
      'MSFT': 'Microsoft Corp.',
      'JPM': 'JPMorgan Chase',
      'XOM': 'ExxonMobil Corp.',
    };
    return names[symbol] ?? symbol;
  }

  String _getImpactReason(String symbol) {
    switch (symbol) {
      case 'AAPL':
        return 'Tariffs hurt supply chain, AI regulation minimal impact';
      case 'TSLA':
        return 'Rate sensitive growth stock, global expansion affected';
      case 'NVDA':
        return 'AI regulation and geopolitical chip restrictions major factors';
      case 'MSFT':
        return 'Enterprise focus provides stability against volatility';
      case 'JPM':
        return 'Benefits from higher rates, domestic focus helps';
      case 'XOM':
        return 'Energy benefits from inflation and geopolitical tension';
      default:
        return 'Multiple factors affecting performance';
    }
  }
}
