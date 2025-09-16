import '../config/scraper_config.dart';
import '../models/article.dart';
import '../utils/adaptive_impact_analyzer.dart';
import 'dart:math' as math;

class ContentAnalyzer {
  // Cache for keyword extraction to avoid redundant processing
  final Map<String, List<String>> _keywordCache = {};
  final Map<String, double> _scoreCache = {};
  final Map<String, String> _summaryCache = {};
  
  List<String> extractKeywords(String content) {
    // Check cache first
    final contentHash = content.hashCode.toString();
    if (_keywordCache.containsKey(contentHash)) {
      return _keywordCache[contentHash]!;
    }
    final words = content.toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 2)
        .toList();

    final keywordCounts = <String, int>{};
    
    // Count occurrences of comprehensive market-related keywords
    for (final keyword in ScraperConfig.marketKeywords) {
      final keywordLower = keyword.toLowerCase();
      int count = 0;
      
      // Direct matches
      if (content.toLowerCase().contains(keywordLower)) {
        count += keywordLower.split(' ').length; // Multi-word keywords get higher weight
      }
      
      // Word-level matches for single words
      if (!keywordLower.contains(' ')) {
        count += words.where((word) => 
            word == keywordLower || 
            word.contains(keywordLower) ||
            keywordLower.contains(word)).length;
      }
      
      if (count > 0) {
        keywordCounts[keyword] = count;
      }
    }

    // Check for priority stock tickers with company names
    for (final ticker in ScraperConfig.priorityTickers) {
      int count = 0;
      final companyName = ScraperConfig.tickerToCompany[ticker];
      
      // Ticker symbol matches
      if (content.toUpperCase().contains('\$${ticker}') ||
          content.toUpperCase().contains('${ticker} ') ||
          content.toUpperCase().contains(' ${ticker}') ||
          words.any((word) => word.toUpperCase() == ticker)) {
        count += 2; // Higher weight for ticker symbols
      }
      
      // Company name matches
      if (companyName != null && content.toLowerCase().contains(companyName.toLowerCase())) {
        count += 1;
      }
      
      if (count > 0) {
        keywordCounts[ticker] = count;
      }
    }

    // Return top keywords sorted by frequency
    final sortedKeywords = keywordCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    final result = sortedKeywords
        .take(10) // Limit to top 10 keywords
        .map((entry) => entry.key)
        .toList();
    
    // Cache the result
    _keywordCache[contentHash] = result;
    return result;
  }

  double calculateRelevanceScore(String content, List<String> keywords) {
    // Check cache first
    final contentHash = content.hashCode.toString();
    if (_scoreCache.containsKey(contentHash)) {
      return _scoreCache[contentHash]!;
    }
    double score = 0.0;
    final contentLower = content.toLowerCase();
    
    // More nuanced scoring system matching MarketAI's approach
    
    // 1. Base score from comprehensive market keywords
    int keywordMatches = 0;
    for (final keyword in ScraperConfig.marketKeywords) {
      final keywordLower = keyword.toLowerCase();
      if (contentLower.contains(keywordLower)) {
        // Multi-word keywords get higher weight
        final weight = keywordLower.contains(' ') ? 0.15 : 0.08;
        score += weight;
        keywordMatches++;
      }
    }
    
    // 2. Higher score for priority tickers and company names
    for (final ticker in ScraperConfig.priorityTickers) {
      final companyName = ScraperConfig.tickerToCompany[ticker];
      
      // Ticker symbol matches
      if (contentLower.contains(ticker.toLowerCase()) ||
          content.toUpperCase().contains('\$${ticker}') ||
          content.toUpperCase().contains('${ticker} ')) {
        score += 0.25;
      }
      
      // Company name matches
      if (companyName != null && contentLower.contains(companyName.toLowerCase())) {
        score += 0.2;
      }
    }
    
    // 3. Title/headline bonus (first 150 chars)
    final titlePortion = content.length > 150 ? content.substring(0, 150) : content;
    final titleLower = titlePortion.toLowerCase();
    
    int titleKeywords = 0;
    for (final keyword in ScraperConfig.marketKeywords) {
      if (titleLower.contains(keyword.toLowerCase())) {
        score += 0.12;
        titleKeywords++;
      }
    }
    
    // 4. Economic query pattern matching
    for (final query in ScraperConfig.economicQueries) {
      final queryTerms = query.toLowerCase().split(' or ');
      for (final term in queryTerms) {
        final cleanTerm = term.trim().replaceAll(RegExp(r'[^\w\s]'), '');
        if (cleanTerm.isNotEmpty && contentLower.contains(cleanTerm)) {
          score += 0.1;
          break; // Only count once per query pattern
        }
      }
    }
    
    // 5. Density bonus - reward articles with multiple financial terms
    if (keywordMatches > 3) {
      score += 0.1;
    }
    if (keywordMatches > 6) {
      score += 0.1;
    }
    
    // 6. Title density bonus
    if (titleKeywords > 1) {
      score += 0.15;
    }
    
    // Normalize score to 0-1 range with smoother scaling
    return score > 1.0 ? 1.0 : score;
  }

  bool isFinanciallyRelevant(String content) {
    final relevanceScore = calculateRelevanceScore(content, extractKeywords(content));
    return relevanceScore >= ScraperConfig.minRelevanceScore;
  }

  String extractSummary(String content, {int maxLength = 200}) {
    if (content.length <= maxLength) return content;
    
    // Find the first sentence that ends near the max length
    final sentences = content.split(RegExp(r'[.!?]+'));
    String summary = '';
    
    for (final sentence in sentences) {
      if (summary.length + sentence.length > maxLength) {
        break;
      }
      summary += sentence + '. ';
    }
    
    return summary.trim();
  }

  /// Generates a fast 1-2 sentence summary using extractive approach
  String generateQuickSummary(String title, String content) {
    // Cache check
    final contentHash = (title + content).hashCode.toString();
    if (_summaryCache.containsKey(contentHash)) {
      return _summaryCache[contentHash]!;
    }

    // Split into sentences and clean them
    final sentences = content
        .split(RegExp(r'[.!?]+'))
        .map((s) => s.trim())
        .where((s) => s.length > 20 && s.length < 200)
        .toList();

    if (sentences.isEmpty) {
      final summary = title.length > 100 ? '${title.substring(0, 100)}...' : title;
      _summaryCache[contentHash] = summary;
      return summary;
    }

    // Score sentences based on:
    // 1. Position (first sentences are often most important)
    // 2. Financial keyword density
    // 3. Length (not too short, not too long)
    final scoredSentences = <MapEntry<String, double>>[];
    
    for (int i = 0; i < sentences.length && i < 10; i++) {
      final sentence = sentences[i];
      double score = 0.0;
      
      // Position bonus (earlier sentences are more important)
      score += (10 - i) * 0.1;
      
      // Financial keyword bonus
      final lowerSentence = sentence.toLowerCase();
      int keywordCount = 0;
      for (final keyword in ScraperConfig.marketKeywords.take(50)) {
        if (lowerSentence.contains(keyword.toLowerCase())) {
          keywordCount++;
        }
      }
      score += keywordCount * 0.3;
      
      // Stock ticker bonus
      for (final ticker in ScraperConfig.priorityTickers) {
        if (lowerSentence.contains(ticker.toLowerCase()) || 
            lowerSentence.contains('\$${ticker.toLowerCase()}')) {
          score += 0.5;
        }
      }
      
      // Length penalty for very long sentences
      if (sentence.length > 150) {
        score -= 0.2;
      }
      
      // Avoid sentences that are just quotes or references
      if (sentence.contains('"') || sentence.startsWith('According to') || 
          sentence.startsWith('The report') || sentence.startsWith('Source:')) {
        score -= 0.3;
      }
      
      scoredSentences.add(MapEntry(sentence, score));
    }
    
    // Sort by score and take top 1-2 sentences
    scoredSentences.sort((a, b) => b.value.compareTo(a.value));
    
    String summary;
    if (scoredSentences.isNotEmpty) {
      final topSentence = scoredSentences.first.key;
      
      // If the top sentence is very short, try to add a second one
      if (topSentence.length < 80 && scoredSentences.length > 1) {
        final secondSentence = scoredSentences[1].key;
        if (topSentence.length + secondSentence.length < 200) {
          summary = '$topSentence. $secondSentence.';
        } else {
          summary = '$topSentence.';
        }
      } else {
        summary = '$topSentence.';
      }
    } else {
      // Fallback to first sentence
      summary = sentences.isNotEmpty ? '${sentences.first}.' : title;
    }
    
    // Ensure summary isn't too long
    if (summary.length > 200) {
      summary = '${summary.substring(0, 197)}...';
    }
    
    _summaryCache[contentHash] = summary;
    return summary;
  }

  /// Analyzes an article and returns it with adaptive impact analysis and summary included
  Future<Article> analyzeArticleWithImpact(Article article) async {
    final impactAnalysis = await AdaptiveImpactAnalyzer.analyzeArticle(article);
    final summary = generateQuickSummary(article.title, article.content);
    
    return Article(
      title: article.title,
      content: article.content,
      url: article.url,
      source: article.source,
      publishedAt: article.publishedAt,
      author: article.author,
      imageUrl: article.imageUrl,
      keywords: article.keywords,
      relevanceScore: article.relevanceScore,
      impactAnalysis: impactAnalysis,
      summary: summary,
    );
  }
}
