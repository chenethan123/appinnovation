# MarketAI Development Workflows

## 1. New Feature Development Workflow

### Pre-Development Checklist
```bash
# 1. Check git status and clean working directory
git status
git restore . # if needed to clean modified files
flutter clean

# 2. Verify current branch
git branch --show-current

# 3. Create feature branch (if needed)
git checkout -b feature/new-feature-name

# 4. Verify app builds and runs
flutter pub get
flutter run --debug
```

### Development Steps
1. **Read existing code** - Always check related files first
2. **Follow coding standards** - Reference `/lib/coding_standards.md`
3. **Add mounted checks** - For all StatefulWidget setState calls
4. **Test on iPhone 16 Pro** - Primary mobile target
5. **Validate macOS compatibility** - Secondary desktop target

### Post-Development Checklist
```bash
# 1. Test core functionality
flutter test

# 2. Verify no build errors
flutter build apk --debug

# 3. Check git status
git status
git add .
git commit -m "feat: descriptive commit message"

# 4. Merge to main (if stable)
git checkout main
git merge feature/new-feature-name
git branch -d feature/new-feature-name
```

## 2. Bug Fix Workflow

### Critical Error Priority Order
1. **setState() after dispose** - HIGHEST PRIORITY
2. **RenderFlex overflow** - HIGH PRIORITY  
3. **RSS feed errors** - EXPECTED (log but don't break)
4. **API timeouts** - Handle gracefully

### setState Error Fix Pattern
```dart
// BEFORE (causes error)
setState(() {
  _data = newData;
});

// AFTER (safe pattern)
if (!mounted) return;
setState(() {
  _data = newData;
});
```

### Layout Overflow Fix Pattern
```dart
// BEFORE (causes overflow)
Row(
  children: [
    Text('Very long text that might overflow'),
    Icon(Icons.star),
  ],
)

// AFTER (responsive)
Row(
  children: [
    Expanded(
      child: Text(
        'Very long text that might overflow',
        overflow: TextOverflow.ellipsis,
      ),
    ),
    Icon(Icons.star),
  ],
)
```

## 3. API Integration Workflow

### Adding New Stock Data Source
```dart
// 1. Create service class in /services
class NewStockService {
  static const String _baseUrl = 'https://api.example.com';
  
  static Future<StockData?> getQuote(String symbol) async {
    try {
      // ALWAYS include error handling
      final response = await http.get(
        Uri.parse('$_baseUrl/$symbol'),
        headers: {'User-Agent': 'MarketAI/1.0'},
      );
      
      if (response.statusCode == 200) {
        return StockData.fromJson(json.decode(response.body));
      }
    } catch (e) {
      print('API Error: $e'); // Log but don't throw
      return null; // Graceful degradation
    }
  }
}

// 2. Update YahooFinanceService to use as fallback
// 3. Test with all 5 core tickers: AAPL, MSFT, AMZN, TSLA, NVDA
// 4. Ensure performance stays under 100ms per request
```

### Adding New News Source
```dart
// 1. Add RSS feed to ArticleScraper
static const List<String> _rssSources = [
  'https://feeds.reuters.com/reuters/businessNews',
  'https://new-source-rss-url.com/feed', // New source
];

// 2. Test scraping returns relevant articles
// 3. Verify content filtering works for MarketAI stocks
// 4. Check AdaptiveImpactAnalyzer processes articles under 100ms
```

## 4. UI Screen Development Workflow

### New Screen Creation Template
```dart
// 1. Create in /screens directory
class NewScreen extends StatefulWidget {
  const NewScreen({super.key});

  @override
  State<NewScreen> createState() => _NewScreenState();
}

class _NewScreenState extends State<NewScreen> {
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return; // CRITICAL: Always check mounted
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // API calls here
      if (!mounted) return; // Check again after async operations
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      appBar: AppBar(title: const Text('New Screen')),
      body: _buildBody(isMobile),
    );
  }

  Widget _buildBody(bool isMobile) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!));
    }

    return Padding(
      padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
      child: Column(
        children: [
          // Educational disclaimer for trading screens
          _buildEducationalDisclaimer(),
          // Main content here
        ],
      ),
    );
  }

  Widget _buildEducationalDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Educational simulation only - Not investment advice',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// 2. Add to main.dart navigation
// 3. Test responsive layout on iPhone 16 Pro and macOS
// 4. Verify educational disclaimers are present
```

## 5. Testing Workflow

### Core Functionality Tests
```bash
# 1. Stock data loading test
flutter run --debug
# Navigate to Home screen
# Verify all 5 core stocks load: AAPL, MSFT, AMZN, TSLA, NVDA
# Check for no setState errors in console

# 2. News scraping test
# Navigate to News screen
# Verify articles load (250+ expected)
# Check AdaptiveImpactAnalyzer processes under 100ms

# 3. Portfolio simulation test
# Navigate to Portfolio screen
# Execute test trade with $10,000 starting balance
# Verify balance updates correctly

# 4. Navigation test
# Test all 7 tabs: Home, Predictions, Simulator, Portfolio, Real Money, News, Learn
# Verify no crashes or layout overflows
```

### Performance Validation
```dart
// Add performance monitoring to critical functions
static Future<ImpactAnalysis> analyzeArticle(Article article) async {
  final stopwatch = Stopwatch()..start();
  
  try {
    // ML processing
    final result = await _processArticle(article);
    
    final elapsedMs = stopwatch.elapsedMilliseconds;
    if (elapsedMs > 100) {
      print('WARNING: Analysis took ${elapsedMs}ms (>100ms limit)');
    }
    
    return result;
  } catch (e) {
    print('Analysis error after ${stopwatch.elapsedMilliseconds}ms: $e');
    return _createFallbackAnalysis(article);
  }
}
```

## 6. Git Workflow

### Branch Strategy
- **main** - Production-ready, stable code
- **feature/feature-name** - New feature development
- **hotfix/issue-name** - Critical bug fixes

### Commit Message Standards
```bash
# Feature commits
git commit -m "feat: add AI analysis screen with prediction graph"

# Bug fix commits  
git commit -m "fix: add mounted checks to prevent setState errors"

# Performance commits
git commit -m "perf: optimize ML analyzer to sub-100ms processing"

# Documentation commits
git commit -m "docs: add development workflows and coding standards"
```

### Pre-Commit Checklist
- [ ] No setState errors in console
- [ ] No RenderFlex overflow warnings
- [ ] All 5 core stocks load successfully
- [ ] Educational disclaimers present
- [ ] Responsive design works on mobile and desktop
- [ ] Performance under 100ms for ML processing
- [ ] Git working directory is clean

## 7. Deployment Preparation Workflow

### Pre-Release Checklist
```bash
# 1. Clean build test
flutter clean
flutter pub get
flutter build apk --release

# 2. Performance validation
# Run app and monitor:
# - Stock loading times < 2 seconds
# - ML analysis < 100ms per article
# - Memory usage stable
# - No memory leaks in long sessions

# 3. Feature completeness
# - All 7 navigation tabs functional
# - Portfolio simulation working with $10K balance
# - News feed loading 250+ articles
# - AI analysis generating predictions
# - Educational disclaimers visible

# 4. Cross-platform testing
# - iPhone 16 Pro simulator
# - macOS desktop app
# - No layout issues or crashes
```

### Release Notes Template
```markdown
## MarketAI v1.0.0 Release Notes

### New Features
- Educational stock market simulation
- Real-time data for 5 core stocks (AAPL, MSFT, AMZN, TSLA, NVDA)
- AI-powered news sentiment analysis
- Practice portfolio with $10,000 starting balance

### Performance Improvements
- ML analysis optimized to <100ms processing time
- Reduced API calls by 50% with focused stock universe
- Mobile-optimized responsive design

### Educational Focus
- Clear disclaimers: "Educational simulation only - Not investment advice"
- Beginner-friendly interface for learning market fundamentals
- Event-driven impact analysis for political/economic news
```
