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

  /// Get general market news with fresh economic updates
  static Future<List<NewsArticle>> getMarketNews({int limit = 20}) async {
    if (!ApiConfig.isNewsApiConfigured) {
      print('NewsAPI key not configured. Using mock data.');
      return _getMockNews();
    }

    try {
      // Get fresh economic news from multiple categories
      List<NewsArticle> allNews = [];
      
      // 1. General economic news
      final economicNews = await _getEconomicNews(limit: limit ~/ 3);
      allNews.addAll(economicNews);
      
      // 2. Market-specific news
      final marketNews = await _getMarketSpecificNews(limit: limit ~/ 3);
      allNews.addAll(marketNews);
      
      // 3. Breaking financial news
      final breakingNews = await _getBreakingFinancialNews(limit: limit ~/ 3);
      allNews.addAll(breakingNews);
      
      // Remove duplicates and sort by publication date
      final uniqueNews = _removeDuplicates(allNews);
      uniqueNews.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      
      return uniqueNews.take(limit).toList();
    } catch (e) {
      print('Error fetching market news: $e');
      return _getMockNews();
    }
  }

  /// Get fresh economic news
  static Future<List<NewsArticle>> _getEconomicNews({int limit = 10}) async {
    final economicQuery = Uri.encodeComponent(
      '(Federal Reserve OR Fed OR interest rates OR inflation OR GDP OR unemployment OR economic data OR recession OR economic growth OR monetary policy) AND (economy OR economic OR financial)'
    );
    
    final url = '${_baseUrl}/everything?q=$economicQuery&language=en&sortBy=publishedAt&apiKey=$_apiKey&pageSize=$limit&domains=${_getFinancialDomains()}&from=${_getFromDate()}';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final articles = (data['articles'] as List)
          .map((article) => NewsArticle.fromNewsApi(article, 'ECONOMY'))
          .toList();
      
      return _filterFinancialNews(articles);
    }
    
    return [];
  }

  /// Get market-specific news
  static Future<List<NewsArticle>> _getMarketSpecificNews({int limit = 10}) async {
    final marketQuery = Uri.encodeComponent(
      '(stock market OR Wall Street OR NYSE OR NASDAQ OR S&P 500 OR Dow Jones OR market volatility OR trading volume OR market cap) AND (stocks OR shares OR trading OR investment)'
    );
    
    final url = '${_baseUrl}/everything?q=$marketQuery&language=en&sortBy=publishedAt&apiKey=$_apiKey&pageSize=$limit&domains=${_getFinancialDomains()}&from=${_getFromDate()}';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final articles = (data['articles'] as List)
          .map((article) => NewsArticle.fromNewsApi(article, 'MARKET'))
          .toList();
      
      return _filterFinancialNews(articles);
    }
    
    return [];
  }

  /// Get breaking financial news
  static Future<List<NewsArticle>> _getBreakingFinancialNews({int limit = 10}) async {
    final breakingQuery = Uri.encodeComponent(
      '(earnings OR merger OR acquisition OR IPO OR bankruptcy OR SEC OR regulatory OR lawsuit OR investigation OR dividend OR buyback OR guidance) AND (financial OR stock OR company)'
    );
    
    final url = '${_baseUrl}/everything?q=$breakingQuery&language=en&sortBy=publishedAt&apiKey=$_apiKey&pageSize=$limit&domains=${_getFinancialDomains()}&from=${_getFromDate()}';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final articles = (data['articles'] as List)
          .map((article) => NewsArticle.fromNewsApi(article, 'BREAKING'))
          .toList();
      
      return _filterFinancialNews(articles);
    }
    
    return [];
  }

  /// Get date string for recent news (last 24 hours)
  static String _getFromDate() {
    final yesterday = DateTime.now().subtract(const Duration(hours: 24));
    return yesterday.toIso8601String().split('T')[0];
  }

  /// Remove duplicate articles based on title similarity
  static List<NewsArticle> _removeDuplicates(List<NewsArticle> articles) {
    final seen = <String>{};
    final unique = <NewsArticle>[];
    
    for (final article in articles) {
      final titleKey = article.title.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();
      if (!seen.contains(titleKey)) {
        seen.add(titleKey);
        unique.add(article);
      }
    }
    
    return unique;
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

  // Get trusted financial news domains for constantly updating news
  static String _getFinancialDomains() {
    final domains = [
      // Major financial news
      'reuters.com',
      'bloomberg.com', 
      'wsj.com',
      'ft.com',
      'marketwatch.com',
      'cnbc.com',
      'finance.yahoo.com',
      
      // Investment & analysis
      'fool.com',
      'seekingalpha.com',
      'barrons.com',
      'investorplace.com',
      'morningstar.com',
      'zacks.com',
      
      // Economic news
      'federalreserve.gov',
      'bls.gov',
      'census.gov',
      'treasury.gov',
      
      // Business news
      'businessinsider.com',
      'forbes.com',
      'fortune.com',
      'economist.com',
      'thestreet.com',
      
      // Tech & innovation
      'techcrunch.com',
      'venturebeat.com',
      'arstechnica.com',
      
      // Alternative sources
      'axios.com',
      'politico.com',
      'npr.org',
      'bbc.com'
    ];
    return domains.join(',');
  }

  // Filter articles for financial relevance with expanded economic terms
  static List<NewsArticle> _filterFinancialNews(List<NewsArticle> articles) {
    final financialKeywords = [
      // Financial metrics
      'earnings', 'revenue', 'profit', 'loss', 'sales', 'income',
      'eps', 'ebitda', 'margin', 'growth', 'decline', 'cash flow',
      
      // Market terms
      'stock', 'share', 'market', 'trading', 'price', 'valuation',
      'market cap', 'volume', 'volatility', 'index', 'futures',
      
      // Economic indicators
      'inflation', 'deflation', 'gdp', 'unemployment', 'jobs report',
      'consumer price index', 'cpi', 'ppi', 'retail sales', 'housing',
      'manufacturing', 'services', 'pmi', 'economic growth',
      
      // Federal Reserve & monetary policy
      'federal reserve', 'fed', 'interest rates', 'rate cut', 'rate hike',
      'monetary policy', 'quantitative easing', 'tapering', 'fomc',
      'jerome powell', 'central bank', 'treasury yields',
      
      // Corporate actions
      'merger', 'acquisition', 'ipo', 'dividend', 'buyback', 
      'split', 'spinoff', 'restructuring', 'bankruptcy', 'delisting',
      
      // Analyst coverage
      'analyst', 'rating', 'upgrade', 'downgrade', 'price target',
      'recommendation', 'outlook', 'forecast', 'consensus',
      
      // Regulatory/Legal
      'sec', 'filing', 'regulation', 'lawsuit', 'settlement',
      'investigation', 'compliance', 'antitrust', 'sanctions',
      
      // Business fundamentals
      'guidance', 'outlook', 'strategy', 'partnership', 'contract',
      'product launch', 'expansion', 'layoffs', 'hiring', 'supply chain',
      
      // Global economic factors
      'trade war', 'tariffs', 'brexit', 'recession', 'recovery',
      'stimulus', 'bailout', 'debt ceiling', 'budget', 'fiscal policy',
      
      // Sector-specific
      'technology', 'healthcare', 'energy', 'finance', 'real estate',
      'commodities', 'oil prices', 'gold', 'crypto', 'bitcoin'
    ];

    return articles.where((article) {
      final content = '${article.title} ${article.summary}'.toLowerCase();
      return financialKeywords.any((keyword) => content.contains(keyword.toLowerCase()));
    }).toList();
  }

  /// Get live economic news with automatic refresh
  static Future<List<NewsArticle>> getLiveEconomicNews({int limit = 30}) async {
    if (!ApiConfig.isNewsApiConfigured) {
      print('NewsAPI key not configured. Using mock data.');
      return _getMockNews();
    }

    try {
      List<NewsArticle> allNews = [];
      
      // Fetch from multiple economic categories simultaneously
      final futures = await Future.wait([
        _getEconomicNews(limit: 15),
        _getMarketSpecificNews(limit: 15),
        _getBreakingFinancialNews(limit: 15),
        _getCentralBankNews(limit: 10),
        _getGlobalEconomicNews(limit: 10),
      ]);
      
      for (final newsList in futures) {
        allNews.addAll(newsList);
      }
      
      // Remove duplicates and sort by recency
      final uniqueNews = _removeDuplicates(allNews);
      uniqueNews.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      
      print('Fetched ${uniqueNews.length} fresh economic news articles');
      return uniqueNews.take(limit).toList();
    } catch (e) {
      print('Error fetching live economic news: $e');
      return _getMockNews();
    }
  }

  /// Get central bank and monetary policy news
  static Future<List<NewsArticle>> _getCentralBankNews({int limit = 10}) async {
    final centralBankQuery = Uri.encodeComponent(
      '(Federal Reserve OR Fed OR Jerome Powell OR FOMC OR interest rates OR monetary policy OR rate cut OR rate hike OR quantitative easing OR treasury yields) AND (economic OR financial OR policy)'
    );
    
    final url = '${_baseUrl}/everything?q=$centralBankQuery&language=en&sortBy=publishedAt&apiKey=$_apiKey&pageSize=$limit&domains=${_getFinancialDomains()}&from=${_getFromDate()}';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final articles = (data['articles'] as List)
          .map((article) => NewsArticle.fromNewsApi(article, 'FED'))
          .toList();
      
      return _filterFinancialNews(articles);
    }
    
    return [];
  }

  /// Get global economic news
  static Future<List<NewsArticle>> _getGlobalEconomicNews({int limit = 10}) async {
    final globalQuery = Uri.encodeComponent(
      '(global economy OR international trade OR tariffs OR trade war OR recession OR economic recovery OR stimulus OR inflation OR supply chain OR commodities OR oil prices) AND (economic OR financial OR global)'
    );
    
    final url = '${_baseUrl}/everything?q=$globalQuery&language=en&sortBy=publishedAt&apiKey=$_apiKey&pageSize=$limit&domains=${_getFinancialDomains()}&from=${_getFromDate()}';
    
    final response = await http.get(Uri.parse(url));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final articles = (data['articles'] as List)
          .map((article) => NewsArticle.fromNewsApi(article, 'GLOBAL'))
          .toList();
      
      return _filterFinancialNews(articles);
    }
    
    return [];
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
        tickers: ['AAPL'],
        sentiment: 0.25,
      ),
      NewsArticle(
        title: 'Tesla Announces New Gigafactory Location, Stock Rises 3%',
        summary: 'Tesla revealed plans for a new Gigafactory in Southeast Asia, marking the company\'s continued global expansion.',
        url: 'https://www.reuters.com/business/autos-transportation/',
        source: 'Reuters',
        publishedAt: DateTime.now().subtract(const Duration(hours: 4)),
        tickers: ['TSLA'],
        sentiment: 0.18,
      ),
      NewsArticle(
        title: 'Microsoft Azure Revenue Growth Slows, Cloud Competition Intensifies',
        summary: 'Microsoft reported slower growth in its Azure cloud platform as competition intensifies.',
        url: 'https://techcrunch.com/category/cloud/',
        source: 'TechCrunch',
        publishedAt: DateTime.now().subtract(const Duration(hours: 6)),
        tickers: ['MSFT'],
        sentiment: -0.05,
      ),
    ];
  }
}
