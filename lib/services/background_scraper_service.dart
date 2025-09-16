import 'dart:async';
import 'dart:isolate';
import '../models/article.dart';
import '../article_scraper.dart';
import '../config/scraper_config.dart';

class BackgroundScraperService {
  static BackgroundScraperService? _instance;
  static BackgroundScraperService get instance => _instance ??= BackgroundScraperService._();
  
  BackgroundScraperService._();

  Timer? _refreshTimer;
  ArticleScraper? _scraper;
  List<Article> _cachedArticles = [];
  DateTime? _lastRefresh;
  bool _isRunning = false;
  bool _isRefreshing = false;
  
  final StreamController<List<Article>> _articlesController = StreamController<List<Article>>.broadcast();
  final StreamController<ScrapingStatus> _statusController = StreamController<ScrapingStatus>.broadcast();

  // Configuration
  Duration refreshInterval = const Duration(minutes: 15);
  int maxCachedArticles = 200;
  double minRelevanceScore = 0.3;

  // Streams for listening to updates
  Stream<List<Article>> get articlesStream => _articlesController.stream;
  Stream<ScrapingStatus> get statusStream => _statusController.stream;

  // Getters
  List<Article> get cachedArticles => List.unmodifiable(_cachedArticles);
  bool get isRunning => _isRunning;
  bool get isRefreshing => _isRefreshing;
  DateTime? get lastRefresh => _lastRefresh;

  /// Start the background scraping service
  Future<void> start({
    Duration? customRefreshInterval,
    List<String>? focusTickers,
  }) async {
    if (_isRunning) {
      print('Background scraper service is already running');
      return;
    }

    print('🚀 Starting RSS-only background scraper service...');
    
    _scraper = ArticleScraper();
    if (customRefreshInterval != null) {
      refreshInterval = customRefreshInterval;
    }

    _isRunning = true;
    _statusController.add(ScrapingStatus.starting);

    // Initial scrape
    await _performScrape(focusTickers);

    // Set up periodic refresh
    _refreshTimer = Timer.periodic(refreshInterval, (_) async {
      if (!_isRefreshing) {
        await _performScrape(focusTickers);
      }
    });

    _statusController.add(ScrapingStatus.running);
    print('✅ Background scraper service started (refresh every ${refreshInterval.inMinutes} minutes)');
  }

  /// Stop the background scraping service
  void stop() {
    if (!_isRunning) return;

    print('🛑 Stopping background scraper service...');
    
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _scraper?.dispose();
    _scraper = null;
    _isRunning = false;
    _isRefreshing = false;

    _statusController.add(ScrapingStatus.stopped);
    print('✅ Background scraper service stopped');
  }

  /// Force refresh articles now
  Future<void> forceRefresh({List<String>? focusTickers}) async {
    if (!_isRunning) {
      throw Exception('Service is not running. Call start() first.');
    }
    
    await _performScrape(focusTickers);
  }

  /// Get articles with optional filtering
  List<Article> getArticles({
    double? minScore,
    List<String>? keywords,
    String? source,
    int? limit,
  }) {
    var articles = _cachedArticles;

    // Apply filters
    if (minScore != null) {
      articles = articles.where((a) => a.relevanceScore >= minScore).toList();
    }
    
    if (keywords != null && keywords.isNotEmpty) {
      articles = articles.where((a) => 
        keywords.any((keyword) => 
          a.title.toLowerCase().contains(keyword.toLowerCase()) ||
          a.content.toLowerCase().contains(keyword.toLowerCase()) ||
          a.keywords.any((k) => k.toLowerCase().contains(keyword.toLowerCase()))
        )
      ).toList();
    }

    if (source != null) {
      articles = articles.where((a) => 
        a.source.toLowerCase().contains(source.toLowerCase())
      ).toList();
    }

    if (limit != null && limit > 0) {
      articles = articles.take(limit).toList();
    }

    return articles;
  }

  /// Get articles for specific tickers
  List<Article> getArticlesForTickers(List<String> tickers, {int? limit}) {
    final tickerKeywords = tickers.map((t) => t.toUpperCase()).toList();
    return getArticles(keywords: tickerKeywords, limit: limit);
  }

  /// Get high relevance articles
  List<Article> getHighRelevanceArticles({double minScore = 0.6, int? limit}) {
    return getArticles(minScore: minScore, limit: limit);
  }

  /// Get service statistics
  Map<String, dynamic> getServiceStats() {
    final sourceCount = <String, int>{};
    final keywordCount = <String, int>{};
    
    for (final article in _cachedArticles) {
      sourceCount[article.source] = (sourceCount[article.source] ?? 0) + 1;
      for (final keyword in article.keywords) {
        keywordCount[keyword] = (keywordCount[keyword] ?? 0) + 1;
      }
    }

    return {
      'is_running': _isRunning,
      'is_refreshing': _isRefreshing,
      'last_refresh': _lastRefresh?.toIso8601String(),
      'cached_articles': _cachedArticles.length,
      'refresh_interval_minutes': refreshInterval.inMinutes,
      'average_relevance': _cachedArticles.isNotEmpty 
          ? _cachedArticles.map((a) => a.relevanceScore).reduce((a, b) => a + b) / _cachedArticles.length
          : 0.0,
      'sources': sourceCount,
      'top_keywords': keywordCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value))
        ..take(10),
    };
  }

  Future<void> _performScrape(List<String>? focusTickers) async {
    if (_isRefreshing || _scraper == null) return;

    _isRefreshing = true;
    _statusController.add(ScrapingStatus.refreshing);

    try {
      print('🔄 Refreshing articles...');
      
      List<Article> newArticles;
      if (focusTickers != null && focusTickers.isNotEmpty) {
        newArticles = await _scraper!.scrapeForTickers(focusTickers);
      } else {
        newArticles = await _scraper!.scrapeAllSources();
      }

      // Filter by relevance
      newArticles = newArticles
          .where((article) => article.relevanceScore >= minRelevanceScore)
          .toList();

      // Merge with existing articles and remove duplicates
      final allArticles = [..._cachedArticles, ...newArticles];
      final uniqueArticles = _removeDuplicates(allArticles);

      // Sort by relevance and published date
      uniqueArticles.sort((a, b) {
        final relevanceCompare = b.relevanceScore.compareTo(a.relevanceScore);
        if (relevanceCompare != 0) return relevanceCompare;
        return b.publishedAt.compareTo(a.publishedAt);
      });

      // Limit cache size
      _cachedArticles = uniqueArticles.take(maxCachedArticles).toList();
      _lastRefresh = DateTime.now();

      // Notify listeners
      _articlesController.add(_cachedArticles);
      _statusController.add(ScrapingStatus.running);

      print('✅ Refreshed: ${newArticles.length} new articles, ${_cachedArticles.length} total cached');
      
    } catch (e) {
      print('❌ Error during scraping: $e');
      _statusController.add(ScrapingStatus.error);
    } finally {
      _isRefreshing = false;
    }
  }

  List<Article> _removeDuplicates(List<Article> articles) {
    final seen = <String>{};
    return articles.where((article) {
      final key = '${article.title.toLowerCase()}_${article.source}';
      if (seen.contains(key)) {
        return false;
      }
      seen.add(key);
      return true;
    }).toList();
  }

  void dispose() {
    stop();
    _articlesController.close();
    _statusController.close();
  }
}

enum ScrapingStatus {
  starting,
  running,
  refreshing,
  stopped,
  error,
}
