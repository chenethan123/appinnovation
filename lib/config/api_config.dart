class ApiConfig {
  // Alpha Vantage API - Free tier: 5 calls/minute, 500/day
  // Get your free API key at: https://www.alphavantage.co/support/#api-key
  static const String alphaVantageApiKey = 'demo'; // Replace with your real API key
  static const String alphaVantageBaseUrl = 'https://www.alphavantage.co/query';
  
  // News API Configuration  
  static const String newsApiKey = ''; // Add your API key here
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
  static bool get isAlphaVantageConfigured => alphaVantageApiKey.isNotEmpty;
  static bool get isNewsApiConfigured => newsApiKey.isNotEmpty;
  static bool get isFinnhubConfigured => finnhubApiKey.isNotEmpty;
  static bool get isPolygonConfigured => polygonApiKey.isNotEmpty;
}
