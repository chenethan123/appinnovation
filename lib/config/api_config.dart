class ApiConfig {
  // Alpha Vantage API - Free tier: 5 calls/minute, 500/day
  // Get your free API key at: https://www.alphavantage.co/support/#api-key
  static const String alphaVantageApiKey = 'demo'; // Replace with your real API key
  static const String alphaVantageBaseUrl = 'https://www.alphavantage.co/query';
  
  // News API Configuration  
  static const String newsApiKey = 'f345494945314a8ab2a46461ee25ccf0'; // NewsAPI key from Flask code
  static const String newsApiBaseUrl = 'https://newsapi.org/v2';
  
  // Finnhub API Configuration (Real-time WebSocket)
  static const String finnhubApiKey = ''; // Add your API key here
  static const String finnhubBaseUrl = 'https://finnhub.io/api/v1';
  static const String finnhubWebSocketUrl = 'wss://ws.finnhub.io';
  
  // Polygon.io API Configuration (Alternative real-time)
  static const String polygonApiKey = ''; // Add your API key here
  static const String polygonWebSocketUrl = 'wss://socket.polygon.io/stocks';
  
  // Yahoo Finance WebSocket (Free alternative)
  static const String yahooFinanceWebSocketUrl = 'wss://streamer.finance.yahoo.com';
  
  // Check if APIs are configured
  static bool get isAlphaVantageConfigured => alphaVantageApiKey.isNotEmpty && alphaVantageApiKey != 'YOUR_ALPHA_VANTAGE_API_KEY';
  static bool get isNewsApiConfigured => newsApiKey.isNotEmpty && newsApiKey != 'YOUR_NEWSAPI_KEY';
  static bool get isFinnhubConfigured => finnhubApiKey.isNotEmpty;
  static bool get isPolygonConfigured => polygonApiKey.isNotEmpty;
}
