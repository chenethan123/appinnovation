# MarketAI - AI-Powered Stock Market Learning App

MarketAI is a comprehensive Flutter app that uses AI to predict stock market reactions based on political and economic trends. It provides an interactive learning system and virtual trading environment for students and new investors.

## Features

### 🤖 AI Market Predictions
- Interactive market simulator with real-time factor adjustments
- Predictions based on tariffs, Fed rates, inflation, geopolitical tension, and AI regulation
- Real-time stock data integration with visual charts

### 📚 Educational System
- Categorized lessons (Stock Market Basics, Political Impact, Economic Indicators, Risk Management)
- Difficulty levels (Beginner, Intermediate, Advanced) with time estimates
- Interactive lesson pages with key takeaways

### 💰 Virtual Trading Portfolio
- Practice trading with customizable fake money ($10,000 default)
- Company search with real stock data
- Portfolio tracking and management
- Buy/sell functionality with position tracking

### 📰 Real-Time Market News
- Live financial news with AI impact analysis
- Market impact scoring (-5 to +5 scale)
- Refresh functionality for latest updates

### 💳 Real Money Trading (Coming Soon)
- Placeholder for future bank integration
- Security and compliance features planned

## API Setup

To enable real-time data, you need to configure API keys in `/lib/config/api_config.dart`:

### 1. Alpha Vantage (Stock Data)
- Get free API key: https://www.alphavantage.co/support/#api-key
- Free tier: 5 calls/minute, 500/day
- Replace `YOUR_ALPHA_VANTAGE_API_KEY_HERE` with your key

### 2. News API (Market News)
- Get free API key: https://newsapi.org/register
- Free tier: 1000 requests/month
- Replace `YOUR_NEWS_API_KEY_HERE` with your key

### 3. Finnhub (Alternative Stock Data)
- Get free API key: https://finnhub.io/register
- Free tier: 60 calls/minute
- Replace `YOUR_FINNHUB_API_KEY_HERE` with your key

## Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Configure API keys in `/lib/config/api_config.dart`
4. Run the app:
   ```bash
   flutter run -d macos
   ```

## Dependencies

- `provider` - State management
- `dio` - HTTP client for API calls
- `web_socket_channel` - Real-time data streaming
- `fl_chart` - Interactive charts and graphs
- `intl` - Number and currency formatting

## Architecture

- **Providers**: State management for portfolio data
- **Services**: API integrations for stocks and news
- **Screens**: Main app screens with navigation
- **Models**: Data models for lessons and stocks
- **Config**: API configuration and constants

## Target Audience

- High school and college students learning about investing
- Small business owners interested in market trends
- Anyone wanting to understand how political/economic events affect stocks

## Key Differentiator

MarketAI's unique value is its AI-powered analysis of how political and economic changes affect specific stocks, helping users understand complex market influences they might not consider on their own.
