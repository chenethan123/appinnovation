import 'dart:convert';
import 'dart:async';
import 'dart:collection';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import '../models/article.dart';
import '../config/scraper_config.dart';
import '../utils/content_analyzer.dart';

class RssScraper {
  final http.Client _client = http.Client();
  final ContentAnalyzer _analyzer = ContentAnalyzer();
  final Map<String, _CachedFeed> _feedCache = {};
  static const Duration _cacheExpiry = Duration(minutes: 15);

  Future<List<Article>> scrapeAllFeeds() async {
    // Use concurrent processing with controlled parallelism
    final semaphore = Semaphore(ScraperConfig.maxConcurrentRequests);
    final futures = <Future<List<Article>>>[];
    
    for (var entry in ScraperConfig.rssFeeds.entries) {
      futures.add(_scrapeFeedConcurrent(entry.value, entry.key, semaphore));
    }
    
    // Wait for all feeds to complete
    final results = await Future.wait(futures, eagerError: false);
    
    // Flatten results
    List<Article> allArticles = [];
    for (var articles in results) {
      allArticles.addAll(articles);
    }
    
    return _filterAndRankArticles(allArticles);
  }
  
  Future<List<Article>> _scrapeFeedConcurrent(String feedUrl, String sourceName, Semaphore semaphore) async {
    return await semaphore.acquire(() async {
      try {
        return await scrapeFeed(feedUrl, sourceName);
      } catch (e) {
        print('Error scraping $sourceName: $e');
        return <Article>[];
      }
    });
  }

  Future<List<Article>> scrapeFeed(String feedUrl, String sourceName) async {
    // Check cache first
    final cached = _feedCache[feedUrl];
    if (cached != null && !cached.isExpired) {
      return cached.articles;
    }
    
    try {
      final response = await _client.get(
        Uri.parse(feedUrl),
        headers: {
          'User-Agent': 'ArticleScraper/1.0 (Financial News Aggregator)',
          'Accept': 'application/rss+xml, application/xml, text/xml',
          'Accept-Encoding': 'gzip, deflate',
        },
      ).timeout(Duration(seconds: 10)); // Add timeout

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch RSS feed: ${response.statusCode}');
      }

      final document = XmlDocument.parse(response.body);
      final items = document.findAllElements('item');
      
      // Process items in parallel batches
      final articles = await _processItemsBatch(items.take(ScraperConfig.maxArticlesPerSource).toList(), sourceName);
      
      // Cache the results
      _feedCache[feedUrl] = _CachedFeed(articles, DateTime.now());
      
      return articles;
    } catch (e) {
      print('Error scraping RSS feed $feedUrl: $e');
      // Return cached data if available, even if expired
      return cached?.articles ?? [];
    }
  }
  
  Future<List<Article>> _processItemsBatch(List<XmlElement> items, String sourceName) async {
    const batchSize = 10;
    final articles = <Article>[];
    
    for (int i = 0; i < items.length; i += batchSize) {
      final batch = items.skip(i).take(batchSize);
      final batchFutures = batch.map((item) => _parseRssItemAsync(item, sourceName)).toList();
      final batchResults = await Future.wait(batchFutures, eagerError: false);
      
      articles.addAll(batchResults.where((article) => article != null).cast<Article>());
    }
    
    return articles;
  }
  
  Future<Article?> _parseRssItemAsync(XmlElement item, String sourceName) async {
    try {
      return await _parseRssItem(item, sourceName);
    } catch (e) {
      return null;
    }
  }

  Future<Article?> _parseRssItem(XmlElement item, String sourceName) async {
    final title = item.findElements('title').first.text.trim();
    final link = item.findElements('link').first.text.trim();
    final description = item.findElements('description').firstOrNull?.text.trim() ?? '';
    
    // Parse publication date
    DateTime publishedAt = DateTime.now();
    final pubDateElement = item.findElements('pubDate').firstOrNull;
    if (pubDateElement != null) {
      try {
        publishedAt = DateTime.parse(pubDateElement.text);
      } catch (e) {
        // Try alternative date formats
        try {
          publishedAt = _parseRssDate(pubDateElement.text);
        } catch (e) {
          // Use current time as fallback
        }
      }
    }

    // Extract author if available
    String? author;
    final authorElement = item.findElements('author').firstOrNull ??
                         item.findElements('dc:creator').firstOrNull;
    if (authorElement != null) {
      author = authorElement.text.trim();
    }

    // Clean and analyze content
    final cleanContent = _cleanHtmlContent(description);
    if (cleanContent.length < ScraperConfig.minContentLength) {
      return null;
    }

    final keywords = _analyzer.extractKeywords(title + ' ' + cleanContent);
    final relevanceScore = _analyzer.calculateRelevanceScore(
      title + ' ' + cleanContent,
      keywords,
    );

    final article = Article(
      title: title,
      content: cleanContent,
      url: link,
      source: sourceName,
      publishedAt: publishedAt,
      author: author,
      keywords: keywords,
      relevanceScore: relevanceScore,
    );

    // Add impact analysis to the article
    return await _analyzer.analyzeArticleWithImpact(article);
  }

  DateTime _parseRssDate(String dateString) {
    // Handle RFC 2822 format (common in RSS)
    final patterns = [
      RegExp(r'(\w{3}), (\d{1,2}) (\w{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2})'),
      RegExp(r'(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2}):(\d{2})'),
    ];
    
    for (var pattern in patterns) {
      final match = pattern.firstMatch(dateString);
      if (match != null) {
        try {
          return DateTime.parse(dateString);
        } catch (e) {
          continue;
        }
      }
    }
    
    return DateTime.now();
  }

  String _cleanHtmlContent(String htmlContent) {
    // Remove HTML tags and decode entities
    return htmlContent
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  List<Article> _filterAndRankArticles(List<Article> articles) {
    return articles
        .where((article) => 
            article.relevanceScore >= ScraperConfig.minRelevanceScore &&
            article.content.length >= ScraperConfig.minContentLength &&
            article.content.length <= ScraperConfig.maxContentLength)
        .toList()
      ..sort((a, b) => b.relevanceScore.compareTo(a.relevanceScore));
  }

  void dispose() {
    _client.close();
    _feedCache.clear();
  }
}

class _CachedFeed {
  final List<Article> articles;
  final DateTime timestamp;
  
  _CachedFeed(this.articles, this.timestamp);
  
  bool get isExpired => DateTime.now().difference(timestamp) > RssScraper._cacheExpiry;
}

class Semaphore {
  final int maxCount;
  int _currentCount;
  final Queue<Completer<void>> _waitQueue = Queue<Completer<void>>();
  
  Semaphore(this.maxCount) : _currentCount = maxCount;
  
  Future<T> acquire<T>(Future<T> Function() operation) async {
    await _acquire();
    try {
      return await operation();
    } finally {
      _release();
    }
  }
  
  Future<void> _acquire() async {
    if (_currentCount > 0) {
      _currentCount--;
      return;
    }
    
    final completer = Completer<void>();
    _waitQueue.add(completer);
    return completer.future;
  }
  
  void _release() {
    if (_waitQueue.isNotEmpty) {
      final completer = _waitQueue.removeFirst();
      completer.complete();
    } else {
      _currentCount++;
    }
  }
}
