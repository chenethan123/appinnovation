import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/portfolio_provider.dart';
import '../widgets/realtime_price_widget.dart';
import '../widgets/portfolio_summary_card.dart';
import '../widgets/trending_stocks_card.dart';
import '../widgets/ai_insights_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MarketAI'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Implement notifications
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Market Overview
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Market Overview',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const MarketStatusWidget(),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text('S&P 500', style: TextStyle(fontSize: 12)),
                            RealtimePriceWidget(
                              symbol: 'SPY',
                              showSymbol: false,
                              priceStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              changeStyle: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('NASDAQ', style: TextStyle(fontSize: 12)),
                            RealtimePriceWidget(
                              symbol: 'QQQ',
                              showSymbol: false,
                              priceStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              changeStyle: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('Apple', style: TextStyle(fontSize: 12)),
                            RealtimePriceWidget(
                              symbol: 'AAPL',
                              showSymbol: false,
                              priceStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              changeStyle: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Portfolio Summary
            const PortfolioSummaryCard(),
            const SizedBox(height: 20),
            
            // AI Insights
            const AIInsightsCard(),
            const SizedBox(height: 20),
            
            // Trending Stocks
            const TrendingStocksCard(),
          ],
        ),
      ),
    );
  }
}
