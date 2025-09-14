import 'package:flutter/material.dart';

class NewsArticle {
  final String title;
  final String summary;
  final String url;
  final String source;
  final DateTime publishedAt;
  final List<String> tickers;
  final double sentiment;
  final String stockImpact;
  final String impactDirection;

  NewsArticle({
    required this.title,
    required this.summary,
    required this.url,
    required this.source,
    required this.publishedAt,
    required this.tickers,
    this.sentiment = 0.0,
    this.stockImpact = '',
    this.impactDirection = 'neutral',
  });

  /// Create NewsArticle from NewsAPI response format
  factory NewsArticle.fromNewsApi(Map<String, dynamic> json, String ticker) {
    final title = json['title'] ?? 'No Title';
    final description = json['description'] ?? 'No description available';
    final content = '$title $description';
    
    // Analyze stock impact from content
    final impactAnalysis = _analyzeStockImpact(content, ticker);
    
    return NewsArticle(
      title: title,
      summary: description,
      url: json['url'] ?? '',
      source: json['source']?['name'] ?? 'Unknown Source',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ?? DateTime.now(),
      tickers: [ticker],
      sentiment: 0.0, // Neutral sentiment for NewsAPI
      stockImpact: impactAnalysis['impact'] ?? '',
      impactDirection: impactAnalysis['direction'] ?? 'neutral',
    );
  }

  /// Analyze stock impact from news content
  static Map<String, String> _analyzeStockImpact(String content, String ticker) {
    final contentLower = content.toLowerCase();
    
    // Bullish indicators
    final bullishKeywords = [
      'beats expectations', 'exceeds forecast', 'strong earnings', 'revenue growth',
      'profit surge', 'upgrade', 'buy rating', 'price target raised', 'outperform',
      'positive outlook', 'expansion', 'partnership', 'acquisition', 'innovation',
      'market share gain', 'dividend increase', 'buyback', 'strong demand',
      'record sales', 'breakthrough', 'approval', 'contract win'
    ];
    
    // Bearish indicators
    final bearishKeywords = [
      'misses expectations', 'below forecast', 'weak earnings', 'revenue decline',
      'profit drop', 'downgrade', 'sell rating', 'price target cut', 'underperform',
      'negative outlook', 'layoffs', 'lawsuit', 'investigation', 'recall',
      'market share loss', 'dividend cut', 'debt concerns', 'weak demand',
      'disappointing sales', 'setback', 'rejection', 'loss of contract'
    ];
    
    int bullishScore = 0;
    int bearishScore = 0;
    List<String> foundIndicators = [];
    
    // Count bullish indicators
    for (String keyword in bullishKeywords) {
      if (contentLower.contains(keyword)) {
        bullishScore++;
        foundIndicators.add('📈 ${keyword.toUpperCase()}');
      }
    }
    
    // Count bearish indicators
    for (String keyword in bearishKeywords) {
      if (contentLower.contains(keyword)) {
        bearishScore++;
        foundIndicators.add('📉 ${keyword.toUpperCase()}');
      }
    }
    
    // Determine overall direction and impact
    String direction = 'neutral';
    String impact = '';
    
    if (bullishScore > bearishScore) {
      direction = 'bullish';
      impact = foundIndicators.where((i) => i.startsWith('📈')).take(2).join(', ');
    } else if (bearishScore > bullishScore) {
      direction = 'bearish';
      impact = foundIndicators.where((i) => i.startsWith('📉')).take(2).join(', ');
    } else if (bullishScore > 0 || bearishScore > 0) {
      direction = 'mixed';
      impact = foundIndicators.take(2).join(', ');
    }
    
    return {
      'direction': direction,
      'impact': impact,
    };
  }

  /// Create NewsArticle from Alpha Vantage format (for backward compatibility)
  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    List<String> tickers = [];
    if (json['ticker_sentiment'] != null) {
      for (var tickerData in json['ticker_sentiment']) {
        tickers.add(tickerData['ticker']);
      }
    }

    return NewsArticle(
      title: json['title'] ?? 'No Title',
      summary: json['summary'] ?? 'No summary available',
      url: json['url'] ?? '',
      source: json['source'] ?? 'Unknown Source',
      publishedAt: DateTime.tryParse(json['time_published'] ?? '') ?? DateTime.now(),
      tickers: tickers,
      sentiment: double.tryParse(json['overall_sentiment_score']?.toString() ?? '0') ?? 0.0,
    );
  }

  /// Helper method to determine sentiment label from score
  static String _getSentimentLabel(double score) {
    if (score >= 0.35) return 'Bullish';
    if (score >= 0.15) return 'Somewhat Bullish';
    if (score <= -0.35) return 'Bearish';
    if (score <= -0.15) return 'Somewhat Bearish';
    return 'Neutral';
  }

  /// Get sentiment label from score
  String get sentimentLabel {
    return _getSentimentLabel(sentiment);
  }

  /// Get color for sentiment display
  String get sentimentColor {
    switch (sentimentLabel.toLowerCase()) {
      case 'bullish':
      case 'somewhat bullish':
        return 'green';
      case 'bearish':
      case 'somewhat bearish':
        return 'red';
      default:
        return 'gray';
    }
  }

  /// Format published date for display
  String get formattedDate {
    return '${publishedAt.month}/${publishedAt.day}/${publishedAt.year}';
  }

  /// Get truncated summary for preview
  String get truncatedSummary {
    if (summary.length <= 100) return summary;
    return '${summary.substring(0, 100)}...';
  }

  /// Get impact direction color
  Color get impactColor {
    switch (impactDirection) {
      case 'bullish':
        return Colors.green;
      case 'bearish':
        return Colors.red;
      case 'mixed':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  /// Get impact direction icon
  IconData get impactIcon {
    switch (impactDirection) {
      case 'bullish':
        return Icons.trending_up;
      case 'bearish':
        return Icons.trending_down;
      case 'mixed':
        return Icons.trending_flat;
      default:
        return Icons.remove;
    }
  }

  /// Get impact direction label
  String get impactLabel {
    switch (impactDirection) {
      case 'bullish':
        return 'BULLISH';
      case 'bearish':
        return 'BEARISH';
      case 'mixed':
        return 'MIXED';
      default:
        return 'NEUTRAL';
    }
  }

  /// Check if article has impact indicators
  bool get hasImpact => stockImpact.isNotEmpty;
}
