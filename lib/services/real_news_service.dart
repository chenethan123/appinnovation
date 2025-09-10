import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/api_config.dart';

class NewsArticle {
  final String title;
  final String description;
  final String url;
  final String source;
  final DateTime publishedAt;
  final String? imageUrl;
  final String aiImpactAnalysis;
  final double marketImpactScore; // -5 to +5 scale

  NewsArticle({
    required this.title,
    required this.description,
    required this.url,
    required this.source,
    required this.publishedAt,
    this.imageUrl,
    required this.aiImpactAnalysis,
    required this.marketImpactScore,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      url: json['url'] ?? '',
      source: json['source']?['name'] ?? '',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ?? DateTime.now(),
      imageUrl: json['urlToImage'],
      aiImpactAnalysis: _generateAIAnalysis(json['title'] ?? '', json['description'] ?? ''),
      marketImpactScore: _calculateMarketImpact(json['title'] ?? '', json['description'] ?? ''),
    );
  }

  static String _generateAIAnalysis(String title, String description) {
    String content = '$title $description'.toLowerCase();
    
    if (content.contains('fed') || content.contains('interest rate') || content.contains('federal reserve')) {
      return 'Federal Reserve policy changes directly impact borrowing costs and market liquidity, affecting growth stocks and financial sectors.';
    }
    if (content.contains('inflation') || content.contains('cpi') || content.contains('consumer price')) {
      return 'Inflation data influences Fed policy expectations and sector rotation between growth and value stocks.';
    }
    if (content.contains('tariff') || content.contains('trade war') || content.contains('china trade')) {
      return 'Trade policy changes affect supply chains and international companies, particularly tech and manufacturing sectors.';
    }
    if (content.contains('oil') || content.contains('energy') || content.contains('opec')) {
      return 'Energy sector developments impact inflation expectations and geopolitical stability, affecting broader market sentiment.';
    }
    if (content.contains('ai') || content.contains('artificial intelligence') || content.contains('regulation')) {
      return 'AI regulation developments could reshape tech sector valuations and competitive advantages.';
    }
    if (content.contains('election') || content.contains('political') || content.contains('congress')) {
      return 'Political developments influence policy expectations and regulatory environment for various sectors.';
    }
    if (content.contains('earnings') || content.contains('profit') || content.contains('revenue')) {
      return 'Corporate earnings drive individual stock performance and broader market sentiment.';
    }
    
    return 'Market impact depends on investor sentiment and broader economic context.';
  }

  static double _calculateMarketImpact(String title, String description) {
    String content = '$title $description'.toLowerCase();
    double score = 0.0;
    
    // Positive indicators
    if (content.contains('growth') || content.contains('profit') || content.contains('beat estimates')) score += 2.0;
    if (content.contains('rate cut') || content.contains('stimulus')) score += 1.5;
    if (content.contains('peace') || content.contains('agreement') || content.contains('deal')) score += 1.0;
    
    // Negative indicators
    if (content.contains('recession') || content.contains('crisis') || content.contains('crash')) score -= 3.0;
    if (content.contains('rate hike') || content.contains('inflation surge')) score -= 1.5;
    if (content.contains('war') || content.contains('conflict') || content.contains('tension')) score -= 2.0;
    if (content.contains('regulation') || content.contains('investigation')) score -= 1.0;
    
    return score.clamp(-5.0, 5.0);
  }
}

class RealNewsService {
  final Dio _dio = Dio();

  Future<List<NewsArticle>> getMarketNews() async {
    try {
      // Get business and financial news if API key is configured
      if (ApiConfig.isNewsApiConfigured) {
        final response = await _dio.get(
          '${ApiConfig.newsApiBaseUrl}/top-headlines',
          queryParameters: {
            'category': 'business',
            'country': 'us',
            'apiKey': ApiConfig.newsApiKey,
            'pageSize': 20,
          },
        );

        if (response.data['articles'] != null) {
          return (response.data['articles'] as List)
              .map((article) => NewsArticle.fromJson(article))
              .where((article) => _isMarketRelevant(article.title, article.description))
              .toList();
        }
      }
    } catch (e) {
      print('News API Error: $e');
      return _getMockNews();
    }

    return _getMockNews();
  }

  Future<List<NewsArticle>> searchNews(String query) async {
    try {
      if (ApiConfig.isNewsApiConfigured) {
        final response = await _dio.get(
          '${ApiConfig.newsApiBaseUrl}/everything',
          queryParameters: {
            'q': '$query AND (stock OR market OR economy OR fed OR inflation)',
            'sortBy': 'publishedAt',
            'language': 'en',
            'apiKey': ApiConfig.newsApiKey,
            'pageSize': 15,
          },
        );

        if (response.data['articles'] != null) {
          return (response.data['articles'] as List)
              .map((article) => NewsArticle.fromJson(article))
              .toList();
        }
      }
    } catch (e) {
      print('News Search API Error: $e');
      return _getMockNews().where((article) => 
        article.title.toLowerCase().contains(query.toLowerCase()) ||
        article.description.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }

    return [];
  }

  bool _isMarketRelevant(String title, String description) {
    String content = '$title $description'.toLowerCase();
    List<String> marketKeywords = [
      'stock', 'market', 'fed', 'federal reserve', 'inflation', 'economy',
      'earnings', 'trade', 'tariff', 'oil', 'energy', 'bank', 'finance',
      'gdp', 'unemployment', 'interest rate', 'dollar', 'currency'
    ];
    
    return marketKeywords.any((keyword) => content.contains(keyword));
  }

  List<NewsArticle> _getMockNews() {
    return [
      NewsArticle(
        title: 'Federal Reserve Signals Potential Rate Cuts Amid Economic Slowdown',
        description: 'Fed officials hint at possible interest rate reductions as inflation shows signs of cooling and economic growth moderates.',
        url: 'https://example.com/fed-rate-cuts',
        source: 'Financial Times',
        publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
        aiImpactAnalysis: 'Rate cuts typically boost growth stocks and tech companies while reducing bank profitability.',
        marketImpactScore: 2.5,
      ),
      NewsArticle(
        title: 'Tech Earnings Season Shows Mixed Results Amid AI Investment Surge',
        description: 'Major technology companies report varying quarterly results as massive AI infrastructure spending impacts short-term profitability.',
        url: 'https://example.com/tech-earnings',
        source: 'Wall Street Journal',
        publishedAt: DateTime.now().subtract(const Duration(hours: 4)),
        aiImpactAnalysis: 'AI investment creates long-term competitive advantages but pressures near-term margins for tech companies.',
        marketImpactScore: 1.0,
      ),
      NewsArticle(
        title: 'Oil Prices Surge on Middle East Tensions and Supply Concerns',
        description: 'Crude oil jumps 3% as geopolitical tensions escalate and OPEC maintains production cuts.',
        url: 'https://example.com/oil-surge',
        source: 'Reuters',
        publishedAt: DateTime.now().subtract(const Duration(hours: 6)),
        aiImpactAnalysis: 'Higher oil prices benefit energy companies but increase costs for transportation and manufacturing sectors.',
        marketImpactScore: -1.5,
      ),
      NewsArticle(
        title: 'China Trade Relations Show Signs of Improvement',
        description: 'Diplomatic talks suggest potential easing of trade restrictions, benefiting multinational corporations.',
        url: 'https://example.com/china-trade',
        source: 'Bloomberg',
        publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
        aiImpactAnalysis: 'Improved trade relations reduce supply chain costs and tariff burdens for global companies.',
        marketImpactScore: 3.0,
      ),
      NewsArticle(
        title: 'Inflation Data Beats Expectations, Markets Rally',
        description: 'Consumer Price Index comes in lower than forecast, raising hopes for Fed policy pivot.',
        url: 'https://example.com/inflation-data',
        source: 'CNBC',
        publishedAt: DateTime.now().subtract(const Duration(hours: 12)),
        aiImpactAnalysis: 'Lower inflation reduces pressure on Federal Reserve to maintain aggressive monetary policy.',
        marketImpactScore: 2.8,
      ),
    ];
  }
}
