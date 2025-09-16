import '../models/article.dart';
import '../config/scraper_config.dart';
import 'dart:math' as math;

enum ImpactLevel { low, medium, high, critical }
enum SentimentType { bearish, neutral, bullish }

class ImpactAnalysis {
  final ImpactLevel impactLevel;
  final SentimentType sentiment;
  final double confidenceScore;
  final List<String> affectedStocks;
  final String reasoning;
  final Map<String, double> stockImpactScores;

  ImpactAnalysis({
    required this.impactLevel,
    required this.sentiment,
    required this.confidenceScore,
    required this.affectedStocks,
    required this.reasoning,
    required this.stockImpactScores,
  });

  Map<String, dynamic> toJson() {
    return {
      'impactLevel': impactLevel.toString().split('.').last,
      'sentiment': sentiment.toString().split('.').last,
      'confidenceScore': confidenceScore,
      'affectedStocks': affectedStocks,
      'reasoning': reasoning,
      'stockImpactScores': stockImpactScores,
    };
  }
}

class AdaptiveImpactAnalyzer {
  // Mobile-optimized lightweight storage with size limits
  static final Map<String, double> _termImpactWeights = {};
  static final Map<String, double> _termSentimentWeights = {};
  static final Map<String, Map<String, double>> _termStockWeights = {};
  static final Map<String, double> _sourceReliability = {};
  static final Map<String, ImpactAnalysis> _analysisCache = {};
  
  static int _totalArticles = 0;
  
  // Performance constraints for mobile
  static const int _maxCacheSize = 100;
  static const int _maxTerms = 500;
  static const int _maxProcessingTimeMs = 100;
  static const int _maxContentLength = 2000;

  /// Mobile-optimized article analysis with performance constraints
  static Future<ImpactAnalysis> analyzeArticle(Article article) async {
    final stopwatch = Stopwatch()..start();
    final contentHash = '${article.title}${article.content}'.hashCode.toString();
    
    // Check cache first
    if (_analysisCache.containsKey(contentHash)) {
      return _analysisCache[contentHash]!;
    }

    // Truncate content for mobile performance
    final truncatedArticle = _truncateForMobile(article);
    
    try {
      // Extract lightweight features
      final features = _extractLightweightFeatures(truncatedArticle);
      
      // Quick learning update (non-blocking)
      _updateLightweightModels(features, truncatedArticle);
      
      // Fast scoring with early termination
      final scores = _calculateQuickScores(features, truncatedArticle);
      
      // Early termination if processing takes too long
      if (stopwatch.elapsedMilliseconds > _maxProcessingTimeMs) {
        return _createFallbackAnalysis(truncatedArticle);
      }
      
      final analysis = _buildAnalysis(scores, features, truncatedArticle);
      
      // Manage cache size
      _manageCacheSize();
      _analysisCache[contentHash] = analysis;
      
      return analysis;
    } catch (e) {
      // Fallback for any errors
      return _createFallbackAnalysis(truncatedArticle);
    } finally {
      stopwatch.stop();
    }
  }

  /// Mobile-optimized content truncation
  static Article _truncateForMobile(Article article) {
    final truncatedContent = article.content.length > _maxContentLength 
        ? article.content.substring(0, _maxContentLength)
        : article.content;
    
    return Article(
      title: article.title,
      content: truncatedContent,
      url: article.url,
      source: article.source,
      publishedAt: article.publishedAt,
      relevanceScore: article.relevanceScore,
    );
  }

  /// Lightweight feature extraction for mobile
  static Map<String, dynamic> _extractLightweightFeatures(Article article) {
    final features = <String, dynamic>{};
    
    // Simple text processing - no complex n-grams
    final allText = '${article.title} ${article.content}'.toLowerCase();
    final words = allText.replaceAll(RegExp(r'[^\w\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2)
        .take(50) // Limit to first 50 meaningful words
        .toList();
    
    // Only keep important unigrams - no bigrams/trigrams for performance
    final terms = words.where((word) => _isImportantTerm(word)).toList();
    
    features['terms'] = terms;
    features['title_words'] = article.title.toLowerCase()
        .split(' ')
        .where((w) => w.length > 2)
        .take(10)
        .toList();
    
    // Basic features only
    features['source'] = article.source;
    features['source_reliability'] = _sourceReliability[article.source] ?? 0.5;
    features['content_length'] = article.content.length;
    features['relevance_score'] = article.relevanceScore;
    features['is_recent'] = DateTime.now().difference(article.publishedAt).inHours < 24;
    
    return features;
  }

  /// Quick check for important terms
  static bool _isImportantTerm(String term) {
    // Fast whitelist approach instead of complex learning
    if (term.length < 3) return false;
    
    // Check if we've seen this term before and it was significant
    final impact = _termImpactWeights[term];
    final sentiment = _termSentimentWeights[term];
    
    if (impact != null && impact.abs() > 0.2) return true;
    if (sentiment != null && sentiment.abs() > 0.2) return true;
    
    // Basic financial keywords (lightweight hardcoded list)
    const importantKeywords = {
      'earnings', 'revenue', 'profit', 'loss', 'growth', 'decline',
      'market', 'stock', 'price', 'shares', 'trading', 'investment',
      'federal', 'fed', 'rate', 'inflation', 'economy', 'economic'
    };
    
    return importantKeywords.contains(term);
  }

  /// Lightweight model updates
  static void _updateLightweightModels(Map<String, dynamic> features, Article article) {
    _totalArticles++;
    final terms = features['terms'] as List<String>;
    
    // Limit stored terms to prevent memory bloat
    if (_termImpactWeights.length > _maxTerms) {
      _pruneOldTerms();
    }
    
    // Simple learning with fast updates
    final baseImpact = (features['relevance_score'] as double) * 0.5 + 
                     (features['is_recent'] as bool ? 0.3 : 0.0);
    
    final baseSentiment = _inferQuickSentiment(article.title);
    
    // Update only most relevant terms
    for (final term in terms.take(20)) { // Limit to top 20 terms
      _termImpactWeights[term] = (_termImpactWeights[term] ?? 0.5) * 0.9 + baseImpact * 0.1;
      _termSentimentWeights[term] = (_termSentimentWeights[term] ?? 0.0) * 0.9 + baseSentiment * 0.1;
      
      // Simple stock correlation
      _updateStockCorrelations(term, article);
    }
    
    // Update source reliability
    final source = features['source'] as String;
    _sourceReliability[source] = (_sourceReliability[source] ?? 0.5) * 0.95 + baseImpact * 0.05;
  }

  /// Prune old terms to manage memory
  static void _pruneOldTerms() {
    // Remove least impactful terms
    final sortedTerms = _termImpactWeights.entries.toList()
      ..sort((a, b) => a.value.abs().compareTo(b.value.abs()));
    
    final toRemove = sortedTerms.take(_maxTerms ~/ 4).map((e) => e.key).toList();
    for (final term in toRemove) {
      _termImpactWeights.remove(term);
      _termSentimentWeights.remove(term);
      _termStockWeights.remove(term);
    }
  }

  /// Quick sentiment inference
  static double _inferQuickSentiment(String title) {
    final words = title.toLowerCase().split(' ');
    double sentiment = 0.0;
    
    // Simple sentiment keywords
    const positive = {'up', 'rise', 'gain', 'growth', 'profit', 'success', 'strong', 'boost'};
    const negative = {'down', 'fall', 'loss', 'decline', 'drop', 'weak', 'crash', 'fail'};
    
    for (final word in words) {
      if (positive.contains(word)) sentiment += 0.2;
      if (negative.contains(word)) sentiment -= 0.2;
    }
    
    return sentiment.clamp(-1.0, 1.0);
  }

  /// Update stock correlations efficiently
  static void _updateStockCorrelations(String term, Article article) {
    final content = article.content.toLowerCase();
    final title = article.title.toLowerCase();
    
    _termStockWeights[term] ??= {};
    
    for (final ticker in ScraperConfig.priorityTickers) {
      double correlation = 0.0;
      
      if (title.contains(ticker.toLowerCase()) || title.contains('\$${ticker.toLowerCase()}')) {
        correlation = 1.0;
      } else if (content.contains(ticker.toLowerCase())) {
        correlation = 0.5;
      }
      
      final current = _termStockWeights[term]![ticker] ?? 0.0;
      _termStockWeights[term]![ticker] = current * 0.8 + correlation * 0.2;
    }
  }

  /// Fast scoring calculation
  static Map<String, dynamic> _calculateQuickScores(Map<String, dynamic> features, Article article) {
    final terms = features['terms'] as List<String>;
    final titleWords = features['title_words'] as List<String>;
    
    double impactScore = 0.0;
    double sentimentScore = 0.0;
    final stockScores = <String, double>{};
    
    // Quick impact calculation
    for (final term in terms) {
      final weight = _termImpactWeights[term] ?? 0.5;
      impactScore += weight;
    }
    impactScore = (impactScore / terms.length).clamp(0.0, 1.0);
    
    // Quick sentiment calculation
    for (final word in titleWords) {
      sentimentScore += _termSentimentWeights[word] ?? 0.0;
    }
    sentimentScore = (sentimentScore / titleWords.length).clamp(-1.0, 1.0);
    
    // Quick stock scoring
    for (final ticker in ScraperConfig.priorityTickers) {
      double score = 0.0;
      for (final term in terms.take(10)) { // Limit for performance
        score += _termStockWeights[term]?[ticker] ?? 0.0;
      }
      stockScores[ticker] = (score / math.min(10, terms.length)).clamp(0.0, 1.0);
    }
    
    return {
      'impact': impactScore,
      'sentiment': sentimentScore,
      'stocks': stockScores,
    };
  }

  static Map<String, double> _castToStockScores(dynamic stockScores) {
    if (stockScores is Map<String, double>) {
      return stockScores;
    }
    return <String, double>{};
  }

  /// Build final analysis from scores
  static ImpactAnalysis _buildAnalysis(Map<String, dynamic> scores, Map<String, dynamic> features, Article article) {
    final impactScore = scores['impact'] as double;
    final sentimentScore = scores['sentiment'] as double;
    final stockScores = _castToStockScores(scores['stocks']);
    
    // Simple thresholds
    final impactLevel = impactScore > 0.7 ? ImpactLevel.critical :
                       impactScore > 0.5 ? ImpactLevel.high :
                       impactScore > 0.3 ? ImpactLevel.medium : ImpactLevel.low;
    
    final sentiment = sentimentScore > 0.2 ? SentimentType.bullish :
                     sentimentScore < -0.2 ? SentimentType.bearish : SentimentType.neutral;
    
    final affectedStocks = stockScores.entries
        .where((e) => e.value > 0.3)
        .map((e) => e.key)
        .toList()
      ..sort((a, b) => stockScores[b]!.compareTo(stockScores[a]!));
    
    final confidence = math.min(0.9, _totalArticles / 50.0 + impactScore * 0.3);
    
    final reasoning = _generateQuickReasoning(impactScore, sentimentScore, affectedStocks);
    
    return ImpactAnalysis(
      impactLevel: impactLevel,
      sentiment: sentiment,
      confidenceScore: confidence,
      affectedStocks: affectedStocks,
      reasoning: reasoning,
      stockImpactScores: stockScores,
    );
  }

  /// Generate quick reasoning
  static String _generateQuickReasoning(double impactScore, double sentimentScore, List<String> affectedStocks) {
    final reasons = <String>[];
    
    if (impactScore > 0.6) {
      reasons.add('High market impact detected');
    } else if (impactScore > 0.4) {
      reasons.add('Moderate market impact');
    } else {
      reasons.add('Low market impact');
    }
    
    if (sentimentScore.abs() > 0.2) {
      final direction = sentimentScore > 0 ? 'positive' : 'negative';
      reasons.add('$direction sentiment (${(sentimentScore * 100).round()}%)');
    }
    
    if (affectedStocks.isNotEmpty) {
      reasons.add('Affects: ${affectedStocks.take(3).join(', ')}');
    }
    
    return reasons.join('. ');
  }

  /// Fallback analysis for errors or timeouts
  static ImpactAnalysis _createFallbackAnalysis(Article article) {
    // Simple rule-based fallback
    final title = article.title.toLowerCase();
    
    double impactScore = 0.3; // Default low impact
    double sentimentScore = 0.0;
    final stockScores = <String, double>{};
    
    // Basic keyword detection
    if (title.contains('earnings') || title.contains('revenue')) impactScore += 0.3;
    if (title.contains('crash') || title.contains('surge')) impactScore += 0.4;
    
    // Basic sentiment
    if (title.contains('up') || title.contains('gain')) sentimentScore += 0.3;
    if (title.contains('down') || title.contains('loss')) sentimentScore -= 0.3;
    
    // Basic stock detection
    for (final ticker in ScraperConfig.priorityTickers) {
      if (title.contains(ticker.toLowerCase())) {
        stockScores[ticker] = 0.7;
      } else {
        stockScores[ticker] = 0.1;
      }
    }
    
    return ImpactAnalysis(
      impactLevel: impactScore > 0.5 ? ImpactLevel.medium : ImpactLevel.low,
      sentiment: sentimentScore > 0.1 ? SentimentType.bullish : 
                sentimentScore < -0.1 ? SentimentType.bearish : SentimentType.neutral,
      confidenceScore: 0.3, // Low confidence for fallback
      affectedStocks: stockScores.entries.where((e) => e.value > 0.5).map((e) => e.key).toList(),
      reasoning: 'Basic analysis (performance optimized)',
      stockImpactScores: stockScores,
    );
  }

  /// Manage cache size to prevent memory bloat
  static void _manageCacheSize() {
    if (_analysisCache.length > _maxCacheSize) {
      // Remove oldest entries (simple FIFO)
      final keysToRemove = _analysisCache.keys.take(_maxCacheSize ~/ 4).toList();
      for (final key in keysToRemove) {
        _analysisCache.remove(key);
      }
    }
  }

  /// Performance monitoring
  static Map<String, int> getPerformanceStats() {
    return {
      'totalArticles': _totalArticles,
      'cachedAnalyses': _analysisCache.length,
      'learnedTerms': _termImpactWeights.length,
      'memoryUsageKB': (_termImpactWeights.length + _termSentimentWeights.length + _termStockWeights.length) * 8 ~/ 1024,
    };
  }

  /// Batch analysis for multiple articles (mobile-optimized)
  static Future<List<ImpactAnalysis>> analyzeBatch(List<Article> articles) async {
    final results = <ImpactAnalysis>[];
    final stopwatch = Stopwatch()..start();
    
    for (final article in articles.take(10)) { // Limit batch size
      if (stopwatch.elapsedMilliseconds > _maxProcessingTimeMs * 5) {
        // Add fallback analyses for remaining articles
        for (int i = results.length; i < articles.length; i++) {
          results.add(_createFallbackAnalysis(articles[i]));
        }
        break;
      }
      
      results.add(await analyzeArticle(article));
    }
    
    return results;
  }

  /// Clears all learning data (mobile-optimized)
  static void clearLearningData() {
    _termImpactWeights.clear();
    _termSentimentWeights.clear();
    _termStockWeights.clear();
    _sourceReliability.clear();
    _analysisCache.clear();
    _totalArticles = 0;
  }

  /// Reset to factory defaults for testing
  static void resetToDefaults() {
    clearLearningData();
    // Pre-populate with basic financial terms for faster initial performance
    const basicTerms = {
      'earnings': 0.7, 'revenue': 0.6, 'profit': 0.6, 'growth': 0.5,
      'loss': 0.6, 'decline': 0.5, 'crash': 0.8, 'surge': 0.7
    };
    
    for (final entry in basicTerms.entries) {
      _termImpactWeights[entry.key] = entry.value;
    }
  }
}
