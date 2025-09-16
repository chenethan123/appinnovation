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

class DynamicImpactAnalyzer {
  // Dynamic learning storage
  static final Map<String, double> _termImpactScores = {};
  static final Map<String, double> _termSentimentScores = {};
  static final Map<String, Map<String, double>> _termStockCorrelations = {};
  static final Map<String, int> _termFrequency = {};
  static final Map<String, Set<String>> _documentTerms = {};
  static int _totalDocuments = 0;

  // Cache for performance
  static final Map<String, ImpactAnalysis> _analysisCache = {};

  /// Analyzes an article using dynamic, learned patterns
  static ImpactAnalysis analyzeArticle(Article article) {
    final contentHash = '${article.title}${article.content}'.hashCode.toString();
    
    // Check cache first
    if (_analysisCache.containsKey(contentHash)) {
      return _analysisCache[contentHash]!;
    }

    // Extract and process terms
    final terms = _extractTerms(article.title + ' ' + article.content);
    
    // Update learning data
    _updateLearningData(terms, article);
    
    // Calculate impact using TF-IDF and learned patterns
    final impactScore = _calculateDynamicImpactScore(terms, article);
    final impactLevel = _determineImpactLevel(impactScore);
    
    // Calculate sentiment using semantic analysis
    final sentimentScore = _calculateDynamicSentimentScore(terms, article);
    final sentiment = _determineSentiment(sentimentScore);
    
    // Predict affected stocks using correlation analysis
    final stockImpacts = _predictStockImpacts(terms, article);
    final affectedStocks = stockImpacts.entries
        .where((entry) => entry.value > 0.3)
        .map((entry) => entry.key)
        .toList()
      ..sort((a, b) => stockImpacts[b]!.compareTo(stockImpacts[a]!));
    
    // Generate dynamic reasoning
    final reasoning = _generateDynamicReasoning(terms, impactLevel, sentiment, affectedStocks, impactScore, sentimentScore);
    
    // Calculate confidence based on term frequency and correlation strength
    final confidenceScore = _calculateDynamicConfidence(terms, impactScore, sentimentScore, stockImpacts);
    
    final analysis = ImpactAnalysis(
      impactLevel: impactLevel,
      sentiment: sentiment,
      confidenceScore: confidenceScore,
      affectedStocks: affectedStocks,
      reasoning: reasoning,
      stockImpactScores: stockImpacts,
    );

    _analysisCache[contentHash] = analysis;
    return analysis;
  }

  /// Extracts meaningful terms using n-grams and entity recognition
  static List<String> _extractTerms(String content) {
    final words = content.toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 2)
        .toList();

    final terms = <String>{};
    
    // Add unigrams (single words)
    for (final word in words) {
      if (word.length > 3 && !_isStopWord(word)) {
        terms.add(word);
      }
    }
    
    // Add bigrams (two-word phrases)
    for (int i = 0; i < words.length - 1; i++) {
      final bigram = '${words[i]} ${words[i + 1]}';
      if (!_isStopWord(words[i]) && !_isStopWord(words[i + 1])) {
        terms.add(bigram);
      }
    }
    
    // Add trigrams for important financial concepts
    for (int i = 0; i < words.length - 2; i++) {
      final trigram = '${words[i]} ${words[i + 1]} ${words[i + 2]}';
      if (_isFinancialConcept(trigram)) {
        terms.add(trigram);
      }
    }

    return terms.toList();
  }

  /// Updates learning data with new article information
  static void _updateLearningData(List<String> terms, Article article) {
    _totalDocuments++;
    final docId = article.url;
    
    // Update term frequencies
    for (final term in terms) {
      _termFrequency[term] = (_termFrequency[term] ?? 0) + 1;
      
      // Track which documents contain this term
      _documentTerms[term] = _documentTerms[term] ?? <String>{};
      _documentTerms[term]!.add(docId);
    }
    
    // Learn impact patterns from article metadata
    _learnImpactPatterns(terms, article);
    
    // Learn sentiment patterns
    _learnSentimentPatterns(terms, article);
    
    // Learn stock correlation patterns
    _learnStockCorrelations(terms, article);
  }

  /// Learns impact patterns from article characteristics
  static void _learnImpactPatterns(List<String> terms, Article article) {
    // Calculate base impact score from article characteristics
    double baseImpact = 0.0;
    
    // Title prominence (titles are usually more impactful)
    final titleTerms = _extractTerms(article.title);
    baseImpact += titleTerms.length * 0.1;
    
    // Source credibility (some sources are more impactful)
    baseImpact += _getSourceCredibilityScore(article.source);
    
    // Content length (very short or very long articles may be less impactful)
    final contentLength = article.content.length;
    if (contentLength > 500 && contentLength < 2000) {
      baseImpact += 0.2;
    }
    
    // Relevance score influence
    baseImpact += article.relevanceScore * 0.3;
    
    // Update term impact scores using exponential moving average
    for (final term in terms) {
      final currentScore = _termImpactScores[term] ?? 0.5;
      _termImpactScores[term] = currentScore * 0.9 + baseImpact * 0.1;
    }
  }

  /// Learns sentiment patterns from article context
  static void _learnSentimentPatterns(List<String> terms, Article article) {
    // Infer sentiment from article characteristics
    double baseSentiment = 0.0; // -1 to 1 scale
    
    // Analyze title sentiment using simple heuristics
    final title = article.title.toLowerCase();
    if (title.contains('surge') || title.contains('rise') || title.contains('gain') || 
        title.contains('beat') || title.contains('exceed')) {
      baseSentiment += 0.3;
    }
    if (title.contains('fall') || title.contains('drop') || title.contains('decline') || 
        title.contains('miss') || title.contains('disappoint')) {
      baseSentiment -= 0.3;
    }
    
    // Source bias (some sources tend to be more bullish/bearish)
    baseSentiment += _getSourceSentimentBias(article.source);
    
    // Update term sentiment scores
    for (final term in terms) {
      final currentScore = _termSentimentScores[term] ?? 0.0;
      _termSentimentScores[term] = currentScore * 0.9 + baseSentiment * 0.1;
    }
  }

  /// Learns stock correlation patterns
  static void _learnStockCorrelations(List<String> terms, Article article) {
    // Detect stock mentions in content
    final detectedStocks = <String>[];
    final content = article.content.toLowerCase();
    
    for (final ticker in ScraperConfig.priorityTickers) {
      if (content.contains(ticker.toLowerCase()) || 
          content.contains('\$${ticker.toLowerCase()}')) {
        detectedStocks.add(ticker);
      }
      
      // Check company names
      final companyName = ScraperConfig.tickerToCompany[ticker];
      if (companyName != null && content.contains(companyName.toLowerCase())) {
        detectedStocks.add(ticker);
      }
    }
    
    // Update term-stock correlations
    for (final term in terms) {
      _termStockCorrelations[term] = _termStockCorrelations[term] ?? {};
      
      for (final stock in detectedStocks) {
        final currentCorr = _termStockCorrelations[term]![stock] ?? 0.0;
        _termStockCorrelations[term]![stock] = currentCorr * 0.95 + 0.05;
      }
      
      // Decay correlations for stocks not mentioned
      for (final stock in ScraperConfig.priorityTickers) {
        if (!detectedStocks.contains(stock)) {
          final currentCorr = _termStockCorrelations[term]![stock] ?? 0.0;
          _termStockCorrelations[term]![stock] = currentCorr * 0.98;
        }
      }
    }
  }

  /// Calculates impact score using TF-IDF and learned patterns
  static double _calculateDynamicImpactScore(List<String> terms, Article article) {
    double score = 0.0;
    double totalWeight = 0.0;
    
    for (final term in terms) {
      // Calculate TF-IDF score
      final tf = terms.where((t) => t == term).length / terms.length;
      final df = _documentTerms[term]?.length ?? 1;
      final idf = math.log(_totalDocuments / df);
      final tfidf = tf * idf;
      
      // Get learned impact score for this term
      final termImpact = _termImpactScores[term] ?? 0.5;
      
      // Combine TF-IDF with learned impact
      final termScore = tfidf * termImpact;
      score += termScore;
      totalWeight += tfidf;
    }
    
    return totalWeight > 0 ? score / totalWeight : 0.5;
  }

  /// Calculates sentiment score using learned patterns
  static double _calculateDynamicSentimentScore(List<String> terms, Article article) {
    double score = 0.0;
    double totalWeight = 0.0;
    
    for (final term in terms) {
      final tf = terms.where((t) => t == term).length / terms.length;
      final termSentiment = _termSentimentScores[term] ?? 0.0;
      
      score += tf * termSentiment;
      totalWeight += tf;
    }
    
    return totalWeight > 0 ? score / totalWeight : 0.0;
  }

  /// Predicts stock impacts using correlation analysis
  static Map<String, double> _predictStockImpacts(List<String> terms, Article article) {
    final impacts = <String, double>{};
    
    for (final stock in ScraperConfig.priorityTickers) {
      double impact = 0.0;
      double totalWeight = 0.0;
      
      for (final term in terms) {
        final tf = terms.where((t) => t == term).length / terms.length;
        final correlation = _termStockCorrelations[term]?[stock] ?? 0.0;
        
        impact += tf * correlation;
        totalWeight += tf;
      }
      
      impacts[stock] = totalWeight > 0 ? impact / totalWeight : 0.0;
    }
    
    return impacts;
  }

  /// Helper functions
  static bool _isStopWord(String word) {
    const stopWords = {'the', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for', 'of', 'with', 'by', 'is', 'are', 'was', 'were', 'be', 'been', 'have', 'has', 'had', 'will', 'would', 'could', 'should', 'may', 'might', 'can', 'this', 'that', 'these', 'those'};
    return stopWords.contains(word);
  }

  static bool _isFinancialConcept(String trigram) {
    const financialTrigrams = {'federal reserve bank', 'interest rate hike', 'earnings per share', 'price to earnings', 'return on investment', 'gross domestic product'};
    return financialTrigrams.contains(trigram);
  }

  static double _getSourceCredibilityScore(String source) {
    const credibilityScores = {
      'Reuters': 0.9,
      'Bloomberg': 0.9,
      'Wall Street Journal': 0.85,
      'Financial Times': 0.85,
      'MarketWatch': 0.7,
      'Yahoo Finance': 0.6,
      'CNN Business': 0.6,
    };
    return credibilityScores[source] ?? 0.5;
  }

  static double _getSourceSentimentBias(String source) {
    const sentimentBias = {
      'MarketWatch': 0.1,  // Slightly bullish
      'Yahoo Finance': 0.05,
      'Reuters': 0.0,      // Neutral
      'Bloomberg': 0.0,    // Neutral
    };
    return sentimentBias[source] ?? 0.0;
  }

  static ImpactLevel _determineImpactLevel(double score) {
    if (score >= 0.8) return ImpactLevel.critical;
    if (score >= 0.6) return ImpactLevel.high;
    if (score >= 0.4) return ImpactLevel.medium;
    return ImpactLevel.low;
  }

  static SentimentType _determineSentiment(double score) {
    if (score > 0.15) return SentimentType.bullish;
    if (score < -0.15) return SentimentType.bearish;
    return SentimentType.neutral;
  }

  static String _generateDynamicReasoning(List<String> terms, ImpactLevel impact, 
      SentimentType sentiment, List<String> affectedStocks, double impactScore, double sentimentScore) {
    final reasons = <String>[];
    
    // Impact reasoning based on learned patterns
    final topImpactTerms = terms
        .where((term) => (_termImpactScores[term] ?? 0.0) > 0.6)
        .take(3)
        .toList();
    
    if (topImpactTerms.isNotEmpty) {
      reasons.add('High-impact terms detected: ${topImpactTerms.join(', ')}');
    }
    
    // Sentiment reasoning
    final sentimentStrength = sentimentScore.abs();
    if (sentimentStrength > 0.2) {
      reasons.add('Strong ${sentiment.toString().split('.').last} sentiment indicators (${(sentimentScore * 100).round()}%)');
    }
    
    // Stock correlation reasoning
    if (affectedStocks.isNotEmpty) {
      reasons.add('Correlated stocks identified through pattern analysis: ${affectedStocks.take(3).join(', ')}');
    }
    
    // TF-IDF reasoning
    reasons.add('Impact score: ${(impactScore * 100).round()}% based on term frequency and document analysis');
    
    return reasons.join('. ');
  }

  static double _calculateDynamicConfidence(List<String> terms, double impactScore, 
      double sentimentScore, Map<String, double> stockImpacts) {
    double confidence = 0.0;
    
    // Confidence from number of learned terms
    final learnedTerms = terms.where((term) => _termFrequency[term] != null && _termFrequency[term]! > 5).length;
    confidence += (learnedTerms / terms.length) * 0.4;
    
    // Confidence from impact score certainty
    confidence += (impactScore - 0.5).abs() * 0.3;
    
    // Confidence from sentiment score certainty
    confidence += sentimentScore.abs() * 0.2;
    
    // Confidence from stock correlation strength
    final maxStockImpact = stockImpacts.values.isNotEmpty 
        ? stockImpacts.values.reduce((a, b) => a > b ? a : b) 
        : 0.0;
    confidence += maxStockImpact * 0.1;
    
    return confidence.clamp(0.0, 1.0);
  }

  /// Clears the learning cache (useful for testing or reset)
  static void clearLearningData() {
    _termImpactScores.clear();
    _termSentimentScores.clear();
    _termStockCorrelations.clear();
    _termFrequency.clear();
    _documentTerms.clear();
    _analysisCache.clear();
    _totalDocuments = 0;
  }
}
