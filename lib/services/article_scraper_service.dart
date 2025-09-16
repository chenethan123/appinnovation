import '../article_scraper.dart';
import '../models/article.dart';

class ArticleScraperService {
  static final ArticleScraper _scraper = ArticleScraper();

  /// Get high-relevance articles for MarketAI
  static Future<List<Article>> getHighRelevanceArticles({
    double minScore = 0.5,
    int maxArticles = 30,
  }) async {
    try {
      return await _scraper.getHighRelevanceArticles(
        minScore: minScore,
        maxArticles: maxArticles,
      );
    } catch (e) {
      print('Error getting high relevance articles: $e');
      return [];
    }
  }

  /// Get articles for specific tickers
  static Future<List<Article>> getArticlesForTickers(List<String> tickers) async {
    try {
      return await _scraper.scrapeForTickers(tickers);
    } catch (e) {
      print('Error getting articles for tickers: $e');
      return [];
    }
  }

  /// Get all articles from RSS sources
  static Future<List<Article>> getAllArticles() async {
    try {
      return await _scraper.scrapeAllSources();
    } catch (e) {
      print('Error getting all articles: $e');
      return [];
    }
  }

  /// Get articles summary
  static Map<String, dynamic> getArticlesSummary(List<Article> articles) {
    return _scraper.getArticlesSummary(articles);
  }

  /// Dispose resources
  static void dispose() {
    _scraper.dispose();
  }
}
