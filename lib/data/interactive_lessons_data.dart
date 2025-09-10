import '../models/lesson.dart';
import '../models/quiz_question.dart';

class InteractiveLessonsData {
  static List<Lesson> getLessons() {
    return [
      // BEGINNER LESSONS
      Lesson(
        id: 'stocks_basics',
        title: 'What Are Stocks?',
        description: 'Learn the fundamentals of stock ownership and how companies raise money.',
        difficulty: 'beginner',
        estimatedTimeMinutes: 10,
        content: '''
# What Are Stocks?

When you buy a stock, you're purchasing a small piece of ownership in a company. This makes you a **shareholder**.

## Key Concepts:
- **Share**: A unit of ownership in a company
- **Dividend**: Money companies pay to shareholders
- **Market Cap**: Total value of all company shares
- **IPO**: When a company first sells shares to the public

## Why Do Companies Issue Stocks?
Companies sell stocks to raise money for:
- Expanding their business
- Research and development
- Paying off debt
- Building new facilities

## Your Rights as a Shareholder:
- Vote on important company decisions
- Receive dividends (if the company pays them)
- Sell your shares anytime the market is open
''',
        quizQuestions: [
          QuizQuestion(
            question: 'When you buy a stock, what do you become?',
            options: ['A customer', 'A shareholder', 'An employee', 'A creditor'],
            correctAnswerIndex: 1,
            explanation: 'When you buy stock, you become a shareholder - a partial owner of the company.',
            difficulty: 'beginner',
          ),
          QuizQuestion(
            question: 'What is a dividend?',
            options: ['A loan to the company', 'Money paid to shareholders', 'A type of stock', 'Company debt'],
            correctAnswerIndex: 1,
            explanation: 'Dividends are payments companies make to shareholders from their profits.',
            difficulty: 'beginner',
          ),
          QuizQuestion(
            question: 'Why do companies issue stocks?',
            options: ['To pay employees', 'To raise money for business growth', 'To reduce taxes', 'To buy other companies'],
            correctAnswerIndex: 1,
            explanation: 'Companies issue stocks primarily to raise capital for business expansion and operations.',
            difficulty: 'beginner',
          ),
        ],
      ),

      Lesson(
        id: 'supply_demand',
        title: 'Supply and Demand',
        description: 'Understand how stock prices move based on buying and selling pressure.',
        difficulty: 'beginner',
        estimatedTimeMinutes: 12,
        content: '''
# Supply and Demand in Stock Markets

Stock prices move based on **supply** (people selling) and **demand** (people buying).

## Basic Principle:
- **High Demand + Low Supply = Price Goes Up** 📈
- **Low Demand + High Supply = Price Goes Down** 📉

## What Creates Demand?
- Good company news (earnings, new products)
- Positive analyst recommendations
- Market optimism
- Economic growth

## What Creates Supply?
- Bad company news
- Profit-taking by investors
- Market pessimism
- Economic uncertainty

## Example:
If Apple announces a revolutionary new iPhone, many people want to buy Apple stock (high demand). If few people want to sell, the price goes up because buyers compete for limited shares.
''',
        quizQuestions: [
          QuizQuestion(
            question: 'What happens to stock price when demand is high and supply is low?',
            options: ['Price stays the same', 'Price goes down', 'Price goes up', 'Price becomes volatile'],
            correctAnswerIndex: 2,
            explanation: 'When many people want to buy (high demand) but few want to sell (low supply), buyers compete and drive prices up.',
            difficulty: 'beginner',
          ),
          QuizQuestion(
            question: 'Which scenario would likely INCREASE demand for a stock?',
            options: ['Company reports losses', 'CEO resigns unexpectedly', 'Company launches successful new product', 'Economic recession begins'],
            correctAnswerIndex: 2,
            explanation: 'A successful new product launch creates optimism about future profits, increasing demand for the stock.',
            difficulty: 'beginner',
          ),
        ],
      ),

      // INTERMEDIATE LESSONS
      Lesson(
        id: 'financial_statements',
        title: 'Reading Financial Statements',
        description: 'Learn to analyze income statements, balance sheets, and cash flow statements.',
        difficulty: 'intermediate',
        estimatedTimeMinutes: 25,
        content: '''
# Reading Financial Statements

Companies publish three key financial statements quarterly:

## 1. Income Statement (P&L)
Shows company's revenues and expenses over a period.
- **Revenue**: Money earned from sales
- **Net Income**: Profit after all expenses
- **EPS**: Earnings per share

## 2. Balance Sheet
Shows company's assets, liabilities, and equity at a point in time.
- **Assets**: What the company owns
- **Liabilities**: What the company owes
- **Equity**: Shareholders' ownership value

## 3. Cash Flow Statement
Shows how cash moves in and out of the business.
- **Operating Cash Flow**: Cash from business operations
- **Investing Cash Flow**: Cash from investments
- **Financing Cash Flow**: Cash from borrowing/equity

## Key Ratios to Watch:
- **P/E Ratio**: Price divided by earnings per share
- **Debt-to-Equity**: How much debt vs. equity financing
- **ROE**: Return on equity (profitability measure)
''',
        quizQuestions: [
          QuizQuestion(
            question: 'Which financial statement shows a company\'s profitability over a specific period?',
            options: ['Balance Sheet', 'Income Statement', 'Cash Flow Statement', 'Statement of Equity'],
            correctAnswerIndex: 1,
            explanation: 'The Income Statement (P&L) shows revenues, expenses, and net income over a specific period like a quarter or year.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'If a company has a P/E ratio of 20, what does this mean?',
            options: ['The stock costs \$20', 'Investors pay \$20 for every \$1 of earnings', 'The company has 20 employees', 'The stock will gain 20%'],
            correctAnswerIndex: 1,
            explanation: 'P/E ratio of 20 means investors are willing to pay \$20 for every \$1 of annual earnings the company generates.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'A company with high debt-to-equity ratio indicates:',
            options: ['Strong cash position', 'Heavy reliance on borrowed money', 'High profitability', 'Low risk investment'],
            correctAnswerIndex: 1,
            explanation: 'High debt-to-equity ratio means the company uses more borrowed money relative to shareholder equity, indicating higher financial risk.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'Which is most important for assessing a company\'s ability to pay short-term debts?',
            options: ['Revenue growth', 'Current ratio (current assets/current liabilities)', 'P/E ratio', 'Market capitalization'],
            correctAnswerIndex: 1,
            explanation: 'Current ratio measures if a company has enough current assets to cover current liabilities, indicating short-term financial health.',
            difficulty: 'intermediate',
          ),
        ],
      ),

      Lesson(
        id: 'market_analysis',
        title: 'Technical vs Fundamental Analysis',
        description: 'Compare different approaches to evaluating stocks and making investment decisions.',
        difficulty: 'intermediate',
        estimatedTimeMinutes: 20,
        content: '''
# Technical vs Fundamental Analysis

There are two main approaches to analyzing stocks:

## Fundamental Analysis
Focuses on company's intrinsic value based on:
- **Financial statements** and ratios
- **Industry trends** and competition
- **Management quality** and strategy
- **Economic conditions**

**Goal**: Determine if stock is undervalued or overvalued

## Technical Analysis
Focuses on price patterns and market behavior:
- **Chart patterns** (support, resistance, trends)
- **Trading volume** and momentum
- **Moving averages** and indicators
- **Market sentiment** and psychology

**Goal**: Predict short-term price movements

## Which Approach to Use?
- **Long-term investors**: Primarily fundamental analysis
- **Day traders**: Primarily technical analysis
- **Most successful investors**: Combine both approaches

## Key Indicators:
- **RSI**: Relative Strength Index (overbought/oversold)
- **MACD**: Moving Average Convergence Divergence
- **Bollinger Bands**: Price volatility bands
''',
        quizQuestions: [
          QuizQuestion(
            question: 'Fundamental analysis primarily focuses on:',
            options: ['Chart patterns', 'Company\'s financial health and intrinsic value', 'Trading volume', 'Price momentum'],
            correctAnswerIndex: 1,
            explanation: 'Fundamental analysis evaluates a company\'s financial statements, business model, and intrinsic value to determine if it\'s a good investment.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'Which investor type would most likely use technical analysis?',
            options: ['Long-term value investor', 'Day trader', 'Dividend investor', 'Index fund investor'],
            correctAnswerIndex: 1,
            explanation: 'Day traders focus on short-term price movements and use technical analysis to identify entry and exit points.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'RSI (Relative Strength Index) above 70 typically indicates:',
            options: ['Stock is undervalued', 'Stock is overbought', 'Company is profitable', 'High dividend yield'],
            correctAnswerIndex: 1,
            explanation: 'RSI above 70 suggests a stock may be overbought and due for a price correction downward.',
            difficulty: 'intermediate',
          ),
        ],
      ),

      // ADVANCED LESSONS
      Lesson(
        id: 'options_derivatives',
        title: 'Options and Derivatives',
        description: 'Advanced trading instruments including calls, puts, and risk management strategies.',
        difficulty: 'advanced',
        estimatedTimeMinutes: 35,
        content: '''
# Options and Derivatives

Options are contracts that give you the **right** (not obligation) to buy or sell a stock at a specific price.

## Types of Options:

### Call Options
- **Right to BUY** a stock at strike price
- **Bullish strategy** - you think price will go up
- **Limited risk** (premium paid) vs **unlimited upside**

### Put Options  
- **Right to SELL** a stock at strike price
- **Bearish strategy** - you think price will go down
- **Limited risk** (premium paid) vs **high upside**

## Key Terms:
- **Strike Price**: The price at which you can exercise the option
- **Expiration Date**: When the option expires
- **Premium**: Cost to buy the option
- **In-the-Money**: Option has intrinsic value
- **Out-of-the-Money**: Option has no intrinsic value

## Advanced Strategies:
- **Covered Call**: Own stock + sell call option
- **Protective Put**: Own stock + buy put option
- **Iron Condor**: Complex multi-leg strategy
- **Straddle**: Buy call and put with same strike

## Risks:
- **Time Decay**: Options lose value as expiration approaches
- **Volatility Risk**: Price swings affect option values
- **Leverage Risk**: Small moves create large gains/losses
''',
        quizQuestions: [
          QuizQuestion(
            question: 'You buy a call option with strike price \$100. The stock is currently at \$105. What is this option\'s status?',
            options: ['Out-of-the-money', 'At-the-money', 'In-the-money', 'Expired'],
            correctAnswerIndex: 2,
            explanation: 'When the stock price (\$105) is above the call option strike price (\$100), the option is in-the-money and has intrinsic value of \$5.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'What happens to option values as expiration date approaches?',
            options: ['They increase due to time premium', 'They decrease due to time decay', 'They remain constant', 'They become more volatile'],
            correctAnswerIndex: 1,
            explanation: 'Time decay (theta) causes options to lose value as expiration approaches, especially for out-of-the-money options.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'A protective put strategy involves:',
            options: ['Selling a put option', 'Buying a stock and a put option', 'Buying two call options', 'Selling a covered call'],
            correctAnswerIndex: 1,
            explanation: 'A protective put involves owning the stock and buying a put option to limit downside risk - like insurance for your stock position.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'Which factor does NOT directly affect option pricing?',
            options: ['Stock price volatility', 'Time to expiration', 'Company\'s dividend policy', 'Risk-free interest rate'],
            correctAnswerIndex: 2,
            explanation: 'While dividends can affect stock price, the company\'s dividend policy is not a direct input in the Black-Scholes option pricing model. The main factors are stock price, strike price, time to expiration, volatility, and risk-free rate.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'An iron condor strategy profits when:',
            options: ['Stock price moves significantly up or down', 'Stock price stays within a specific range', 'Volatility increases dramatically', 'Interest rates rise'],
            correctAnswerIndex: 1,
            explanation: 'An iron condor is a neutral strategy that profits when the stock price stays within the range defined by the short strikes, benefiting from time decay and low volatility.',
            difficulty: 'advanced',
          ),
        ],
      ),

      Lesson(
        id: 'portfolio_theory',
        title: 'Modern Portfolio Theory',
        description: 'Advanced concepts of diversification, risk management, and optimal portfolio construction.',
        difficulty: 'advanced',
        estimatedTimeMinutes: 30,
        content: '''
# Modern Portfolio Theory

Developed by Harry Markowitz, MPT shows how to build optimal portfolios that maximize returns for a given level of risk.

## Core Principles:

### Diversification
- **Don't put all eggs in one basket**
- Combine assets with **low correlation**
- Reduces portfolio risk without sacrificing returns

### Risk vs Return
- **Higher returns require higher risk**
- **Efficient frontier**: Optimal risk/return combinations
- **Sharpe ratio**: Return per unit of risk

## Key Concepts:

### Beta (β)
- Measures stock's sensitivity to market movements
- **β = 1**: Moves with market
- **β > 1**: More volatile than market
- **β < 1**: Less volatile than market

### Alpha (α)
- Excess return beyond what beta predicts
- **Positive alpha**: Outperforming expectations
- **Negative alpha**: Underperforming expectations

### Correlation
- How assets move relative to each other
- **+1**: Perfect positive correlation
- **0**: No correlation
- **-1**: Perfect negative correlation

## Portfolio Construction:
1. **Asset Allocation**: Stocks, bonds, commodities, REITs
2. **Geographic Diversification**: Domestic vs international
3. **Sector Diversification**: Technology, healthcare, finance, etc.
4. **Rebalancing**: Periodically adjust to target allocation

## Advanced Metrics:
- **Value at Risk (VaR)**: Maximum expected loss
- **Maximum Drawdown**: Largest peak-to-trough decline
- **Information Ratio**: Risk-adjusted active return
''',
        quizQuestions: [
          QuizQuestion(
            question: 'A stock with Beta = 1.5 means:',
            options: ['It\'s 50% more expensive than average', 'It moves 1.5 times more than the market', 'It pays 1.5% dividends', 'It has 1.5 times more shares'],
            correctAnswerIndex: 1,
            explanation: 'Beta measures volatility relative to the market. Beta = 1.5 means the stock typically moves 1.5 times as much as the overall market.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'The efficient frontier represents:',
            options: ['The fastest trading algorithms', 'Optimal risk-return combinations for portfolios', 'The most profitable stocks', 'Market opening times'],
            correctAnswerIndex: 1,
            explanation: 'The efficient frontier shows portfolios that offer the highest expected return for each level of risk, representing optimal diversification.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'Two assets with correlation of -0.8 would:',
            options: ['Move in the same direction strongly', 'Move in opposite directions strongly', 'Have no relationship', 'Both be very risky'],
            correctAnswerIndex: 1,
            explanation: 'Correlation of -0.8 indicates strong negative correlation - when one asset goes up, the other tends to go down significantly.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'What is the primary benefit of international diversification?',
            options: ['Higher returns guaranteed', 'Reduced correlation with domestic markets', 'Lower transaction costs', 'Simplified tax reporting'],
            correctAnswerIndex: 1,
            explanation: 'International diversification reduces portfolio risk because foreign markets often have lower correlation with domestic markets, providing better risk-adjusted returns.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'A portfolio\'s Sharpe ratio of 1.2 indicates:',
            options: ['12% annual return', '1.2 units of return per unit of risk', '1.2 times market volatility', '120% correlation with market'],
            correctAnswerIndex: 1,
            explanation: 'Sharpe ratio measures risk-adjusted return. A ratio of 1.2 means the portfolio generates 1.2 units of excess return for each unit of risk taken.',
            difficulty: 'advanced',
          ),
        ],
      ),

      Lesson(
        id: 'macroeconomic_factors',
        title: 'Macroeconomic Factors',
        description: 'How interest rates, inflation, GDP, and monetary policy affect stock markets.',
        difficulty: 'advanced',
        estimatedTimeMinutes: 28,
        content: '''
# Macroeconomic Factors Affecting Markets

Understanding how economic indicators influence stock prices is crucial for advanced investing.

## Interest Rates
### Federal Reserve Policy
- **Rate increases**: Generally negative for stocks (higher borrowing costs)
- **Rate decreases**: Generally positive for stocks (cheaper money)
- **Yield curve**: Relationship between short and long-term rates

### Impact on Sectors:
- **Banks**: Benefit from higher rates (wider spreads)
- **REITs**: Hurt by higher rates (compete with bonds)
- **Growth stocks**: More sensitive to rate changes

## Inflation
### Effects on Markets:
- **Moderate inflation (2-3%)**: Generally good for stocks
- **High inflation**: Erodes purchasing power, hurts valuations
- **Deflation**: Can signal economic weakness

### Inflation Hedges:
- **Commodities**: Gold, oil, agricultural products
- **Real Estate**: Property values often rise with inflation
- **TIPS**: Treasury Inflation-Protected Securities

## GDP and Economic Growth
- **GDP growth**: Indicates economic health
- **Recession indicators**: Inverted yield curve, unemployment
- **Leading indicators**: Consumer confidence, manufacturing PMI

## Currency Effects
- **Strong dollar**: Hurts multinational companies' overseas earnings
- **Weak dollar**: Benefits exporters and international revenues
- **Currency hedging**: How companies protect against FX risk

## Geopolitical Factors:
- **Trade wars**: Tariffs affect specific sectors
- **Political stability**: Affects investor confidence
- **Global events**: Pandemics, wars, natural disasters
''',
        quizQuestions: [
          QuizQuestion(
            question: 'When the Federal Reserve raises interest rates, which sector typically benefits most?',
            options: ['Technology growth stocks', 'Real Estate Investment Trusts (REITs)', 'Banking sector', 'Utility companies'],
            correctAnswerIndex: 2,
            explanation: 'Banks benefit from higher interest rates because they can charge more for loans while paying relatively less on deposits, widening their profit margins.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'An inverted yield curve (short-term rates > long-term rates) often predicts:',
            options: ['Economic expansion', 'Rising inflation', 'Economic recession', 'Currency devaluation'],
            correctAnswerIndex: 2,
            explanation: 'Inverted yield curves have historically been reliable predictors of economic recessions, as they indicate pessimistic long-term economic outlook.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'Which scenario would likely cause the US dollar to strengthen?',
            options: ['Fed cuts interest rates', 'US inflation rises above target', 'US economic growth accelerates vs other countries', 'US trade deficit increases'],
            correctAnswerIndex: 2,
            explanation: 'Stronger US economic growth relative to other countries attracts foreign investment, increasing demand for US dollars and strengthening the currency.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'During periods of high inflation, which investment typically performs best?',
            options: ['Long-term bonds', 'Growth stocks with no profits', 'Commodities and real assets', 'Cash and savings accounts'],
            correctAnswerIndex: 2,
            explanation: 'Commodities and real assets (like real estate) tend to maintain or increase value during inflation, serving as inflation hedges.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'What does a high VIX (Volatility Index) reading typically indicate?',
            options: ['Market complacency', 'Low trading volume', 'Market fear and uncertainty', 'Strong economic growth'],
            correctAnswerIndex: 2,
            explanation: 'VIX measures market volatility and fear. High VIX readings indicate investors expect significant market turbulence and uncertainty.',
            difficulty: 'advanced',
          ),
        ],
      ),

      // EXPERT LEVEL
      Lesson(
        id: 'algorithmic_trading',
        title: 'Algorithmic Trading Concepts',
        description: 'Understanding how algorithms and quantitative strategies dominate modern markets.',
        difficulty: 'advanced',
        estimatedTimeMinutes: 40,
        content: '''
# Algorithmic Trading in Modern Markets

Over 80% of stock trading is now done by algorithms. Understanding this landscape is crucial for individual investors.

## Types of Algorithmic Trading:

### High-Frequency Trading (HFT)
- **Microsecond execution** speeds
- **Arbitrage opportunities** across exchanges
- **Market making** and liquidity provision
- **Impact**: Reduced spreads but increased complexity

### Quantitative Strategies
- **Statistical arbitrage**: Exploit price relationships
- **Momentum strategies**: Follow price trends
- **Mean reversion**: Bet on price normalization
- **Factor investing**: Target specific risk factors

## Machine Learning in Trading:
- **Pattern recognition** in price data
- **Sentiment analysis** of news and social media
- **Alternative data**: Satellite imagery, credit card transactions
- **Neural networks** for prediction models

## Market Microstructure:
- **Order types**: Market, limit, stop, iceberg orders
- **Dark pools**: Hidden liquidity venues
- **Payment for order flow**: How brokers make money
- **Market fragmentation**: Multiple trading venues

## Impact on Individual Investors:
### Advantages:
- **Lower transaction costs**
- **Better price discovery**
- **Increased liquidity**

### Challenges:
- **Flash crashes** and volatility spikes
- **Information disadvantage**
- **Need for different strategies**

## Surviving the Algo World:
1. **Focus on longer timeframes** (algorithms dominate short-term)
2. **Use fundamental analysis** (harder for algos to replicate)
3. **Avoid emotional trading** (algos exploit human psychology)
4. **Understand market structure** (know how your orders are executed)
''',
        quizQuestions: [
          QuizQuestion(
            question: 'What percentage of stock trading is estimated to be algorithmic?',
            options: ['About 30%', 'About 50%', 'About 80%', 'About 95%'],
            correctAnswerIndex: 2,
            explanation: 'Over 80% of stock trading volume is now generated by algorithmic trading systems, fundamentally changing market dynamics.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'High-frequency trading primarily profits from:',
            options: ['Long-term value investing', 'Exploiting tiny price differences across microseconds', 'Dividend income', 'Currency fluctuations'],
            correctAnswerIndex: 1,
            explanation: 'HFT algorithms profit from tiny price discrepancies that exist for microseconds, using speed advantages to capture small but frequent profits.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'Dark pools are designed to:',
            options: ['Increase market transparency', 'Hide large orders from public view', 'Provide after-hours trading', 'Offer cryptocurrency trading'],
            correctAnswerIndex: 1,
            explanation: 'Dark pools allow institutional investors to trade large blocks without revealing their intentions to the public market, reducing market impact.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'Which strategy is most effective for individual investors in an algo-dominated market?',
            options: ['Day trading against algorithms', 'High-frequency scalping', 'Long-term fundamental analysis', 'Copying algorithmic trades'],
            correctAnswerIndex: 2,
            explanation: 'Individual investors should focus on longer timeframes and fundamental analysis, where human judgment and patience can outperform algorithmic strategies.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'Payment for order flow means:',
            options: ['Paying extra fees for faster execution', 'Brokers receive money for routing orders to specific market makers', 'Algorithms paying for market data', 'Exchanges charging for access'],
            correctAnswerIndex: 1,
            explanation: 'Payment for order flow is when market makers pay brokers for the right to execute their customers\' orders, which can create conflicts of interest.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'Alternative data in algorithmic trading includes:',
            options: ['Traditional financial statements', 'Satellite imagery of retail parking lots', 'Standard economic indicators', 'Historical stock prices'],
            correctAnswerIndex: 1,
            explanation: 'Alternative data includes non-traditional sources like satellite imagery, social media sentiment, credit card transactions, and other real-world indicators that can predict company performance.',
            difficulty: 'advanced',
          ),
        ],
      ),
    ];
  }
}
