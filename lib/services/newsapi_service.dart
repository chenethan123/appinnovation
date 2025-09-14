import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_article.dart';
import '../config/api_config.dart';

class NewsApiService {
  static String get _baseUrl => ApiConfig.newsApiBaseUrl;
  static String get _apiKey => ApiConfig.newsApiKey;
  
  // Core tickers for news filtering
  static const List<String> coreTickers = [
    'AAPL', 'MSFT', 'AMZN', 'TSLA', 'NVDA', 'SPY'
  ];

  /// Get stock-specific news for a ticker
  static Future<List<NewsArticle>> getStockNews(String ticker, {int limit = 5}) async {
    try {
      if (!ApiConfig.isNewsApiConfigured) {
        print('NewsAPI key not configured, using mock data');
        return _getMockNews().take(limit).toList();
      }

      final companyName = _getCompanyName(ticker);
      final financialQuery = _buildFinancialQuery(companyName, ticker);
      final url = 'https://newsapi.org/v2/everything?q=$financialQuery&language=en&sortBy=publishedAt&apiKey=${ApiConfig.newsApiKey}&pageSize=10&domains=${_getFinancialDomains()}';
      
      print('Making NewsAPI call for $ticker: $url');
      
      final response = await http.get(Uri.parse(url));
      print('NewsAPI Response Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final allArticles = (data['articles'] as List)
            .map((article) => NewsArticle.fromNewsApi(article, ticker))
            .toList();
        
        // Filter for financial relevance
        final financialArticles = _filterFinancialNews(allArticles);
        
        print('Successfully fetched ${financialArticles.length} financial news articles for $ticker');
        return financialArticles.take(limit).toList();
      } else {
        print('NewsAPI error: ${response.statusCode} - ${response.body}');
        return _getMockNews().take(limit).toList();
      }
    } catch (e) {
      print('Error fetching news for $ticker: $e');
      return _getMockNews().take(limit).toList();
    }
  }

  /// Get stock-related news articles using NewsAPI
  static Future<List<NewsArticle>> getStockNewsOld(String stockSymbol, {int limit = 20}) async {
    if (!ApiConfig.isNewsApiConfigured) {
      print('NewsAPI key not configured. Using mock data.');
      return _getMockNews();
    }

    try {
      // Get company name for better search results
      final searchTerm = _getCompanyName(stockSymbol);
      
      final url = Uri.parse(
        '$_baseUrl/everything?q=$searchTerm&language=en&sortBy=publishedAt&apiKey=$_apiKey&pageSize=$limit'
      );

      print('Making NewsAPI call for $stockSymbol: $url');

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'MarketAI/1.0',
        },
      );

      print('NewsAPI Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['status'] == 'ok' && data['articles'] != null) {
          final List<dynamic> articles = data['articles'];
          print('Successfully fetched ${articles.length} news articles for $stockSymbol');
          
          return articles.map((article) => NewsArticle.fromNewsApi(article, stockSymbol)).toList();
        } else {
          print('NewsAPI Error: ${data['message'] ?? 'Unknown error'}');
          return _getMockNews();
        }
      } else {
        print('HTTP Error: ${response.statusCode} - ${response.body}');
        return _getMockNews();
      }
    } catch (e) {
      print('Error fetching news for $stockSymbol: $e');
      return _getMockNews();
    }
  }

  /// Get general market news
  static Future<List<NewsArticle>> getMarketNews({int limit = 20}) async {
    if (!ApiConfig.isNewsApiConfigured) {
      print('NewsAPI key not configured. Using mock data.');
      return _getMockNews();
    }

    try {
      final financialQuery = Uri.encodeComponent('(stock market OR financial markets OR Wall Street OR Federal Reserve OR interest rates OR inflation OR GDP OR economic data) AND (earnings OR trading OR investment OR analyst OR price OR market cap)');
      final url = '${_baseUrl}/everything?q=$financialQuery&language=en&sortBy=publishedAt&apiKey=$_apiKey&pageSize=${limit * 2}&domains=${_getFinancialDomains()}';

      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final allArticles = (data['articles'] as List)
            .map((article) => NewsArticle.fromNewsApi(article, 'MARKET'))
            .toList();
        
        // Filter for financial relevance
        final financialArticles = _filterFinancialNews(allArticles);
        
        return financialArticles.take(limit).toList();
      } else {
        print('NewsAPI error: ${response.statusCode}');
        return _getMockNews();
      }
    } catch (e) {
      print('Error fetching market news: $e');
      return _getMockNews();
    }
  }

  /// Get news for multiple stocks (like core tickers)
  static Future<List<NewsArticle>> getCoreStocksNews({int limit = 30}) async {
    List<NewsArticle> allNews = [];
    
    for (String ticker in coreTickers) {
      final stockNews = await getStockNews(ticker, limit: 5);
      allNews.addAll(stockNews);
    }
    
    // Sort by publication date (newest first)
    allNews.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    
    return allNews.take(limit).toList();
  }

  // Helper method to get company name from ticker
  static String _getCompanyName(String ticker) {
    switch (ticker.toUpperCase()) {
      case 'AAPL':
        return 'Apple Inc';
      case 'MSFT':
        return 'Microsoft';
      case 'AMZN':
        return 'Amazon';
      case 'TSLA':
        return 'Tesla';
      case 'NVDA':
        return 'NVIDIA';
      case 'SPY':
        return 'S&P 500';
      default:
        return ticker;
    }
  }

  // Build financial-focused search query
  static String _buildFinancialQuery(String companyName, String ticker) {
    final financialKeywords = [
      'earnings', 'revenue', 'profit', 'stock', 'shares', 'market', 
      'financial', 'investment', 'analyst', 'price target', 'upgrade', 
      'downgrade', 'SEC filing', 'quarterly results', 'guidance'
    ];
    
    // Combine company name with financial keywords
    final query = '$companyName AND (${financialKeywords.join(' OR ')})';
    return Uri.encodeComponent(query);
  }

  // Get trusted financial news domains
  static String _getFinancialDomains() {
    final domains = [
      'reuters.com',
      'bloomberg.com', 
      'wsj.com',
      'marketwatch.com',
      'cnbc.com',
      'finance.yahoo.com',
      'fool.com',
      'seekingalpha.com',
      'barrons.com',
      'investorplace.com'
    ];
    return domains.join(',');
  }

  // Filter articles for financial relevance
  static List<NewsArticle> _filterFinancialNews(List<NewsArticle> articles) {
    final financialKeywords = [
      // Financial metrics
      'earnings', 'revenue', 'profit', 'loss', 'sales', 'income',
      'eps', 'ebitda', 'margin', 'growth', 'decline',
      
      // Market terms
      'stock', 'share', 'market', 'trading', 'price', 'valuation',
      'market cap', 'volume', 'volatility',
      
      // Corporate actions
      'merger', 'acquisition', 'ipo', 'dividend', 'buyback', 
      'split', 'spinoff', 'restructuring',
      
      // Analyst coverage
      'analyst', 'rating', 'upgrade', 'downgrade', 'price target',
      'recommendation', 'outlook', 'forecast',
      
      // Regulatory/Legal
      'sec', 'filing', 'regulation', 'lawsuit', 'settlement',
      'investigation', 'compliance',
      
      // Business fundamentals
      'guidance', 'outlook', 'strategy', 'partnership', 'contract',
      'product launch', 'expansion', 'layoffs', 'hiring'
    ];

    return articles.where((article) {
      final content = '${article.title} ${article.summary}'.toLowerCase();
      return financialKeywords.any((keyword) => content.contains(keyword.toLowerCase()));
    }).toList();
  }

  /// Mock news data for fallback
  static List<NewsArticle> _getMockNews() {
    return [
      NewsArticle(
        title: 'Apple Reports Strong Q4 Earnings, iPhone Sales Exceed Expectations',
        summary: 'Apple Inc. reported quarterly earnings that beat analyst expectations, driven by strong iPhone 15 sales and growing services revenue.',
        url: 'https://www.marketwatch.com/story/apple-stock',
        source: 'MarketWatch',
        publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
        imageUrl: 'https://via.placeholder.com/400x200',
        tickers: ['AAPL'],
        sentimentScore: 0.25,
        sentimentLabel: 'Bullish',
        relevanceScore: 85,
      ),
      NewsArticle(
        title: 'Tesla Announces New Gigafactory Location, Stock Rises 3%',
        summary: 'Tesla revealed plans for a new Gigafactory in Southeast Asia, marking the company\'s continued global expansion.',
        url: 'https://www.reuters.com/business/autos-transportation/',
        source: 'Reuters',
        publishedAt: DateTime.now().subtract(const Duration(hours: 4)),
        imageUrl: 'https://via.placeholder.com/400x200',
        tickers: ['TSLA'],
        sentimentScore: 0.18,
        sentimentLabel: 'Bullish',
        relevanceScore: 78,
      ),
      NewsArticle(
        title: 'Microsoft Azure Revenue Growth Slows, Cloud Competition Intensifies',
        summary: 'Microsoft reported slower growth in its Azure cloud platform as competition intensifies.',
        url: 'https://techcrunch.com/category/cloud/',
        source: 'TechCrunch',
        publishedAt: DateTime.now().subtract(const Duration(hours: 6)),
        imageUrl: 'https://via.placeholder.com/400x200',
        tickers: ['MSFT'],
        sentimentScore: -0.05,
        sentimentLabel: 'Neutral',
        relevanceScore: 72,
      ),
    ];
  }
}
