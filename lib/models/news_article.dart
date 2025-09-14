class NewsArticle {
  final String title;
  final String summary;
  final String url;
  final String source;
  final DateTime publishedAt;
  final String? imageUrl;
  final List<String> tickers;
  final double sentimentScore;
  final String sentimentLabel;
  final int relevanceScore;

  NewsArticle({
    required this.title,
    required this.summary,
    required this.url,
    required this.source,
    required this.publishedAt,
    this.imageUrl,
    required this.tickers,
    required this.sentimentScore,
    required this.sentimentLabel,
    required this.relevanceScore,
  });

  /// Create NewsArticle from NewsAPI response format
  factory NewsArticle.fromNewsApi(Map<String, dynamic> json, String ticker) {
    return NewsArticle(
      title: json['title'] ?? 'No Title',
      summary: json['description'] ?? 'No description available',
      url: json['url'] ?? '',
      source: json['source']?['name'] ?? 'Unknown Source',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ?? DateTime.now(),
      imageUrl: json['urlToImage'],
      tickers: [ticker],
      sentimentScore: 0.0, // NewsAPI doesn't provide sentiment, we'll set neutral
      sentimentLabel: 'Neutral',
      relevanceScore: 75, // Default relevance score
    );
  }

  /// Create NewsArticle from Alpha Vantage format (for backward compatibility)
  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    List<String> tickers = [];
    if (json['ticker_sentiment'] != null) {
      for (var tickerData in json['ticker_sentiment']) {
        tickers.add(tickerData['ticker']);
      }
    }

    double sentimentScore = 0.0;
    String sentimentLabel = 'Neutral';
    
    if (json['overall_sentiment_score'] != null) {
      sentimentScore = double.tryParse(json['overall_sentiment_score'].toString()) ?? 0.0;
      sentimentLabel = json['overall_sentiment_label'] ?? _getSentimentLabel(sentimentScore);
    }

    return NewsArticle(
      title: json['title'] ?? 'No Title',
      summary: json['summary'] ?? 'No summary available',
      url: json['url'] ?? '',
      source: json['source'] ?? 'Unknown Source',
      publishedAt: DateTime.tryParse(json['time_published'] ?? '') ?? DateTime.now(),
      imageUrl: json['banner_image'],
      tickers: tickers,
      sentimentScore: sentimentScore,
      sentimentLabel: sentimentLabel,
      relevanceScore: int.tryParse(json['relevance_score']?.toString() ?? '0') ?? 0,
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
    final now = DateTime.now();
    final difference = now.difference(publishedAt);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inMinutes}m ago';
    }
  }

  /// Get truncated summary for preview
  String getTruncatedSummary(int maxLength) {
    if (summary.length <= maxLength) return summary;
    return '${summary.substring(0, maxLength)}...';
  }
}
