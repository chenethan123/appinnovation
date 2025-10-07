# MarketAI Project Rules

## Core Development Principles

### 1. Educational Focus
- Always include educational disclaimers: "Educational simulation only - Not investment advice"
- Prioritize beginner-friendly UI/UX over advanced features
- Focus on cause-and-effect relationships between news and stock movements

### 2. Stock Universe Constraints
- NEVER exceed 5 core stocks: AAPL, MSFT, AMZN, TSLA, NVDA
- Extended universe limited to 10 stocks maximum
- Always use `YahooFinanceService.coreTickers` and `popularTickers` constants
- Performance-optimized for mobile devices

### 3. Flutter Architecture Standards
- Use Provider pattern for state management
- StatefulWidget pattern for screens with proper lifecycle management
- Service layer separation: All external APIs in `/services` directory
- Model-first approach: Define data structures in `/models` before implementation

## Coding Standards

### Naming Conventions
- **Classes**: PascalCase (`YahooFinanceService`, `AdaptiveImpactAnalyzer`)
- **Variables/Methods**: camelCase (`_loadStockData`, `coreTickers`)
- **Private Members**: Underscore prefix (`_stockData`, `_isLoading`)
- **Files**: snake_case (`stock_detail_screen.dart`, `portfolio_provider.dart`)

### Error Handling Requirements
- **Critical**: Always add `if (!mounted) return;` before setState() calls
- **RSS Errors**: Expected and logged but don't break functionality
- **API Timeouts**: Handle gracefully with fallback mechanisms
- **User Errors**: Friendly messages, technical details only in console

### Performance Constraints
- ML processing must complete within 100ms
- Content truncation to 2000 characters maximum
- Cache limits: 100 entries max, automatic cleanup
- Responsive design for iPhone 16 Pro and macOS

## File Organization Rules

```
lib/
├── screens/          # UI screens with StatefulWidget pattern
├── services/         # External API integrations
├── models/          # Data classes with fromJson/toJson
├── providers/       # State management with ChangeNotifier
├── utils/           # Reusable algorithms and utilities
├── widgets/         # Reusable UI components
└── config/          # Configuration constants
```

## Testing Requirements
- Test on iPhone 16 Pro simulator as primary target
- Validate macOS compatibility for desktop experience
- RSS scraping should process 250+ articles successfully
- Stock data should load for all 5 core tickers
- Portfolio simulation should handle trades with $10K starting balance

## Git Workflow Rules
- **Main branch**: Stable, production-ready code only
- **Feature branches**: For experimental features
- **Always check**: `git status` before major changes
- **Clean working directory**: Use `git restore` when switching contexts
- **Build cleanup**: Run `flutter clean` when switching contexts
