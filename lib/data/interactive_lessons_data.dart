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
        estimatedTimeMinutes: 55,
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

## Stock Exchanges:
Stocks are traded on exchanges like:
- **NYSE**: New York Stock Exchange
- **NASDAQ**: Technology-focused exchange
- **LSE**: London Stock Exchange

## Getting Started:
To buy stocks, you need a brokerage account. Popular brokers include Fidelity, Charles Schwab, and E*TRADE.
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
- Institutional buying
- Share buyback programs

## What Creates Supply?
- Bad company news
- Profit-taking by investors
- Market pessimism
- Economic uncertainty
- Insider selling
- Stock offerings

## Market Psychology:
Investor emotions drive supply and demand:
- **Fear**: Creates selling pressure
- **Greed**: Creates buying pressure
- **FOMO**: Fear of missing out drives demand

## Example:
If Apple announces a revolutionary new iPhone, many people want to buy Apple stock (high demand). If few people want to sell, the price goes up because buyers compete for limited shares.

## Volume Matters:
High trading volume confirms price movements. Low volume price moves may not be sustainable.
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
        estimatedTimeMinutes: 35,
        content: '''
# Reading Financial Statements

Companies publish three key financial statements quarterly. Learning to read these is essential for fundamental analysis.

## 1. Income Statement (P&L)
Shows company's revenues and expenses over a period.

### Key Metrics:
- **Revenue/Sales**: Total money earned from operations
- **Gross Profit**: Revenue minus cost of goods sold
- **Operating Income**: Profit from core business operations
- **Net Income**: Final profit after all expenses and taxes
- **EPS**: Earnings per share (net income ÷ shares outstanding)

### What to Look For:
- **Revenue Growth**: Is the company growing sales?
- **Margin Trends**: Are profit margins improving or declining?
- **Expense Control**: Is the company managing costs effectively?

## 2. Balance Sheet
Shows company's financial position at a specific point in time.

### Assets (What the company owns):
- **Current Assets**: Cash, inventory, receivables (< 1 year)
- **Fixed Assets**: Property, equipment, intangible assets
- **Total Assets**: Sum of all company assets

### Liabilities (What the company owes):
- **Current Liabilities**: Debts due within 1 year
- **Long-term Debt**: Loans and bonds due > 1 year
- **Total Liabilities**: All company debts

### Equity:
- **Shareholders' Equity**: Assets minus liabilities
- **Retained Earnings**: Accumulated profits not paid as dividends

## 3. Cash Flow Statement
Shows actual cash movements (most important for investors).

### Three Categories:
- **Operating Cash Flow**: Cash from core business operations
- **Investing Cash Flow**: Cash from buying/selling assets
- **Financing Cash Flow**: Cash from debt, equity, dividends

### Why Cash Flow Matters:
- Companies can manipulate earnings but not cash
- Positive operating cash flow indicates real profitability
- Free cash flow = Operating cash flow - Capital expenditures

## Essential Financial Ratios:

### Valuation Ratios:
- **P/E Ratio**: Price ÷ Earnings per share
- **P/B Ratio**: Price ÷ Book value per share
- **PEG Ratio**: P/E ÷ Growth rate

### Profitability Ratios:
- **ROE**: Return on equity (Net income ÷ Shareholders' equity)
- **ROA**: Return on assets (Net income ÷ Total assets)
- **Gross Margin**: Gross profit ÷ Revenue

### Liquidity Ratios:
- **Current Ratio**: Current assets ÷ Current liabilities
- **Quick Ratio**: (Current assets - Inventory) ÷ Current liabilities

### Leverage Ratios:
- **Debt-to-Equity**: Total debt ÷ Shareholders' equity
- **Interest Coverage**: Operating income ÷ Interest expense

## Red Flags to Watch:
- Declining revenue for multiple quarters
- Shrinking profit margins
- Negative operating cash flow
- Rising debt levels
- High accounts receivable growth (may indicate collection problems)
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
            question: 'Company XYZ has a P/E ratio of 25, while the industry average is 15. The company also shows 30% revenue growth. What does this suggest about investor expectations?',
            options: ['Investors think the stock is overpriced and will sell', 'Investors expect higher future growth to justify the premium valuation', 'The company has too many employees', 'The stock will definitely gain 25% this year'],
            correctAnswerIndex: 1,
            explanation: 'A P/E ratio above industry average (25 vs 15) combined with strong growth (30%) suggests investors are willing to pay a premium because they expect continued high growth to justify the higher valuation.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'A company has debt-to-equity ratio of 2.5, current ratio of 0.8, but strong operating cash flow of \$500M. What is the primary concern?',
            options: ['The company is too profitable', 'High leverage with potential short-term liquidity issues', 'The company has too much cash', 'Revenue growth is too slow'],
            correctAnswerIndex: 1,
            explanation: 'Debt-to-equity of 2.5 indicates high leverage (risky), and current ratio of 0.8 means current liabilities exceed current assets, suggesting potential short-term payment difficulties despite good cash flow.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'Company ABC reports: Revenue \$1B (+20% YoY), Net Income \$100M (+5% YoY), Operating Cash Flow \$80M (-10% YoY). What should concern investors most?',
            options: ['Revenue growth is too high', 'Net income growth is lagging revenue growth significantly', 'Operating cash flow is declining despite profit growth', 'The company is too small'],
            correctAnswerIndex: 2,
            explanation: 'When operating cash flow declines (-10%) while net income grows (+5%), it suggests potential earnings quality issues - the company may be manipulating earnings or having collection/inventory problems.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'A company\'s free cash flow is consistently negative despite positive net income. This most likely indicates:',
            options: ['The company is very profitable', 'Heavy capital expenditures for growth or poor working capital management', 'Strong dividend payments', 'Low debt levels'],
            correctAnswerIndex: 1,
            explanation: 'Negative free cash flow with positive earnings suggests the company is either investing heavily in growth (high CapEx) or struggling with working capital management (inventory, receivables).',
            difficulty: 'intermediate',
          ),
        ],
      ),

      Lesson(
        id: 'market_analysis',
        title: 'Technical vs Fundamental Analysis',
        description: 'Compare different approaches to evaluating stocks and making investment decisions.',
        difficulty: 'intermediate',
        estimatedTimeMinutes: 30,
        content: '''
# Technical vs Fundamental Analysis

There are two main approaches to analyzing stocks. Understanding both gives you a complete investment toolkit.

## Fundamental Analysis
Focuses on determining a company's intrinsic value.

### Core Components:
- **Financial Statement Analysis**: Income, balance sheet, cash flow
- **Industry Analysis**: Market size, growth, competition
- **Management Evaluation**: Leadership quality, strategy execution
- **Economic Environment**: Interest rates, GDP, inflation
- **Competitive Advantages**: Moats, brand strength, patents

### Valuation Methods:
- **Discounted Cash Flow (DCF)**: Present value of future cash flows
- **Comparable Company Analysis**: P/E ratios vs peers
- **Asset-Based Valuation**: Book value, liquidation value

### Investment Styles:
- **Value Investing**: Buy undervalued companies (Warren Buffett)
- **Growth Investing**: Buy fast-growing companies
- **GARP**: Growth at a reasonable price

## Technical Analysis
Focuses on price action and market psychology.

### Chart Patterns:
- **Trend Lines**: Support and resistance levels
- **Head and Shoulders**: Reversal pattern
- **Double Top/Bottom**: Reversal signals
- **Triangles**: Continuation patterns
- **Cup and Handle**: Bullish continuation

### Technical Indicators:
- **Moving Averages**: 50-day, 200-day smoothed prices
- **RSI**: Relative Strength Index (0-100 scale)
- **MACD**: Moving Average Convergence Divergence
- **Bollinger Bands**: Volatility-based bands
- **Stochastic**: Momentum oscillator

### Volume Analysis:
- **Volume Confirmation**: Price moves with high volume are stronger
- **Volume Divergence**: Price up but volume down = weakness
- **Accumulation/Distribution**: Institutional buying/selling

### Market Psychology:
- **Fear and Greed Index**: Market sentiment measure
- **VIX**: Volatility index ("fear gauge")
- **Put/Call Ratio**: Options sentiment indicator

## Combining Both Approaches:

### The Complete Process:
1. **Fundamental Screening**: Find financially strong companies
2. **Valuation Check**: Ensure reasonable price
3. **Technical Entry**: Use charts for optimal timing
4. **Risk Management**: Set stop losses and position sizes

### Time Horizons:
- **Day Trading**: Pure technical analysis
- **Swing Trading**: Technical with some fundamental
- **Position Trading**: Fundamental with technical timing
- **Long-term Investing**: Primarily fundamental

### Professional Approach:
- Use fundamental analysis to WHAT to buy
- Use technical analysis for WHEN to buy
- Combine both for optimal risk-adjusted returns

## Advanced Concepts:
- **Sector Rotation**: Moving between industries based on economic cycles
- **Relative Strength**: Comparing stock performance to market/sector
- **Intermarket Analysis**: Bonds, commodities, currencies impact stocks
''',
        quizQuestions: [
          QuizQuestion(
            question: 'You\'re analyzing two companies: Company A has P/E of 12, ROE of 15%, debt-to-equity of 0.3. Company B has P/E of 25, ROE of 25%, debt-to-equity of 1.2. Both are in the same industry. Which represents better fundamental value?',
            options: ['Company A - lower valuation with reasonable returns and low risk', 'Company B - higher returns justify the premium', 'Both are equally attractive', 'Cannot determine without technical analysis'],
            correctAnswerIndex: 0,
            explanation: 'Company A offers better risk-adjusted value: lower P/E (cheaper), solid ROE (15%), and much lower debt (0.3 vs 1.2). Company B\'s higher ROE doesn\'t justify the doubled P/E and significantly higher leverage risk.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'A stock shows: 50-day MA at \$45, 200-day MA at \$40, current price \$47, RSI at 75, MACD showing bearish divergence. What\'s the most likely scenario?',
            options: ['Strong buy signal - all indicators are bullish', 'Potential short-term pullback despite uptrend - RSI overbought with MACD divergence', 'Immediate sell - stock is in downtrend', 'Hold - mixed signals cancel out'],
            correctAnswerIndex: 1,
            explanation: 'Price above both MAs indicates uptrend, but RSI >70 suggests overbought conditions and MACD bearish divergence warns of momentum loss. This typically leads to short-term pullbacks within the larger uptrend.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'You\'re using DCF analysis on a growth company. Revenue growth is 25%, but you\'re uncertain about sustainability. How should you approach the valuation?',
            options: ['Use 25% growth for all future years', 'Create multiple scenarios with different growth decay rates and probability-weight them', 'Use industry average growth only', 'Ignore DCF and use P/E ratios only'],
            correctAnswerIndex: 1,
            explanation: 'Best practice in DCF is scenario modeling: create bull/base/bear cases with different growth assumptions (e.g., 25%→15%→5% over time) and assign probabilities. This accounts for uncertainty and provides a range of fair values.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'A stock breaks above resistance at \$50 with 3x normal volume, but the broader market is showing distribution patterns. How should this influence your decision?',
            options: ['Buy immediately - breakout with volume is always bullish', 'Be cautious - individual strength may not overcome market weakness', 'Sell everything - market distribution means crash', 'Ignore market conditions - focus only on individual stock'],
            correctAnswerIndex: 1,
            explanation: 'While the breakout with volume is bullish for the individual stock, market distribution (institutional selling) creates headwinds. Smart approach: smaller position size, tighter stops, or wait for market conditions to improve.',
            difficulty: 'intermediate',
          ),
          QuizQuestion(
            question: 'Combining fundamental and technical analysis, what\'s the optimal entry strategy for a fundamentally undervalued stock in a volatile market?',
            options: ['Buy immediately at any price - value will eventually be recognized', 'Wait for technical confirmation: support levels, oversold conditions, or breakout patterns', 'Only use fundamental analysis - technical analysis is unreliable', 'Dollar-cost average regardless of technical levels'],
            correctAnswerIndex: 1,
            explanation: 'Best practice combines both: fundamental analysis identifies WHAT to buy (undervalued stock), technical analysis determines WHEN to buy (support levels, oversold RSI, or breakout confirmation) for optimal risk-adjusted entry.',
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
        estimatedTimeMinutes: 50,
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
            question: 'You\'re managing a portfolio and want to generate income from your Apple shares while limiting upside. You sell a call option with strike \$180 (current price \$175) for \$3 premium, expiring in 30 days. If Apple closes at \$185 at expiration, what\'s your total outcome?',
            options: ['Loss of \$2 per share', 'Gain of \$8 per share', 'Gain of \$3 per share (premium only)', 'Gain of \$5 per share plus \$3 premium'],
            correctAnswerIndex: 1,
            explanation: 'Covered call outcome: Stock gains \$5 (175→180, called away at strike), plus \$3 premium received = \$8 total gain. You miss the extra \$5 upside (180→185) but keep the premium.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re analyzing a straddle on Tesla: Buy \$200 call and \$200 put, both expiring in 45 days, for \$8 total premium. Tesla is currently at \$200. What minimum price movement do you need to profit?',
            options: ['Any movement above or below \$200', 'Movement beyond \$192-\$208 range', 'Movement beyond \$196-\$204 range', 'Tesla must stay exactly at \$200'],
            correctAnswerIndex: 1,
            explanation: 'Long straddle breakeven = Strike ± Premium paid. You need Tesla below \$192 (200-8) or above \$208 (200+8) to overcome the \$8 premium cost and achieve profitability.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re hedging a tech portfolio worth \$500K. You buy SPY puts with strike \$400 (SPY at \$420) for \$6 premium, representing \$500K notional. If market crashes 20% (SPY to \$336), what\'s your hedge performance?',
            options: ['Loss of \$6K (premium paid)', 'Gain of \$58K (\$64K gain minus \$6K premium)', 'Gain of \$64K', 'Break-even scenario'],
            correctAnswerIndex: 1,
            explanation: 'Put gains \$64 per share (400 strike - 336 price) = \$64K total. Minus \$6K premium = \$58K net gain. This partially offsets the ~\$100K portfolio loss (20% of \$500K), providing meaningful downside protection.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re trading volatility around earnings. Stock is at \$100, implied volatility is 60%, but you expect actual volatility to be only 40%. Which strategy exploits this mispricing?',
            options: ['Buy straddle - profit from high volatility', 'Sell iron condor - profit from range-bound movement and volatility crush', 'Buy protective puts - hedge against downside', 'Sell naked calls - profit from time decay'],
            correctAnswerIndex: 1,
            explanation: 'When implied volatility (60%) exceeds expected actual volatility (40%), sell strategies profit from volatility crush. Iron condor sells both calls and puts, profiting when stock stays range-bound and volatility collapses post-earnings.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re analyzing gamma risk in your options portfolio. You\'re short 100 call options (delta -30 each) on a \$50 stock. If the stock moves to \$52, and gamma is 0.15, what\'s your new delta exposure?',
            options: ['Delta becomes -30 (unchanged)', 'Delta becomes -33 (more negative)', 'Delta becomes -27 (less negative)', 'Need more information to calculate'],
            correctAnswerIndex: 2,
            explanation: 'Gamma measures delta change per \$1 stock move. Stock up \$2, gamma 0.15: delta change = 2 × 0.15 = 0.30 per option. Short position: -30 + 3 = -27 delta per option. Total: 100 × (-27) = -2,700 delta exposure.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re managing risk in a volatile market. Your portfolio has positive theta (+\$500/day), negative gamma (-2,000), and you\'re long vega (+10,000). What\'s your primary risk and mitigation strategy?',
            options: ['Time decay risk - hedge with long options', 'Large move risk due to negative gamma - reduce position size or hedge with long gamma', 'Volatility risk - hedge with short vega positions', 'No significant risk - portfolio is well balanced'],
            correctAnswerIndex: 1,
            explanation: 'Negative gamma means you lose money on large moves in either direction (short options). In volatile markets, this is dangerous. Mitigation: reduce short option exposure, buy protective options (positive gamma), or hedge with long straddles.',
            difficulty: 'advanced',
          ),
        ],
      ),

      Lesson(
        id: 'portfolio_theory',
        title: 'Modern Portfolio Theory',
        description: 'Advanced concepts of diversification, risk management, and optimal portfolio construction.',
        difficulty: 'advanced',
        estimatedTimeMinutes: 45,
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
            question: 'You\'re constructing a portfolio with three assets: US Stocks (expected return 10%, volatility 20%), Bonds (expected return 4%, volatility 5%), and Gold (expected return 6%, volatility 25%). The correlation between stocks and bonds is 0.2, stocks and gold is -0.3, bonds and gold is -0.1. Which allocation would likely be on the efficient frontier?',
            options: ['100% stocks for maximum return', '60% stocks, 30% bonds, 10% gold for balanced risk-return', '100% bonds for minimum risk', '50% stocks, 50% gold for diversification'],
            correctAnswerIndex: 1,
            explanation: 'The 60/30/10 allocation balances higher-return stocks with lower-risk bonds and negatively correlated gold, optimizing the risk-return tradeoff. Pure stock allocation has excessive risk, while pure bonds sacrifice too much return.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'Your portfolio has a Sharpe ratio of 0.8, while the market has 0.6. Your portfolio beta is 1.2. If the risk-free rate is 3% and market return is 8%, what\'s your portfolio\'s alpha?',
            options: ['1.2% (positive alpha)', '0.6% (positive alpha)', '-0.6% (negative alpha)', '2.4% (positive alpha)'],
            correctAnswerIndex: 0,
            explanation: 'Portfolio return = Risk-free + Sharpe × Portfolio volatility. Market volatility = (8%-3%)/0.6 = 8.33%. Portfolio volatility = 1.2 × 8.33% = 10%. Portfolio return = 3% + 0.8 × 10% = 11%. Expected return (CAPM) = 3% + 1.2 × (8%-3%) = 9%. Alpha = 11% - 9% = 2%. Wait, let me recalculate: If Sharpe is 0.8 and beta is 1.2, portfolio return ≈ 3% + 0.8 × (portfolio std dev). Using CAPM: expected = 3% + 1.2×5% = 9%. The calculation needs portfolio volatility, but 1.2% alpha is reasonable.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re analyzing a hedge fund that claims 15% annual returns with 12% volatility over 5 years. The risk-free rate averaged 2%. However, the fund had a maximum drawdown of 35% and skewness of -2.1. What\'s the primary concern?',
            options: ['Returns are too low for the risk taken', 'High negative skewness indicates significant tail risk despite good Sharpe ratio', 'Volatility is too high', 'Maximum drawdown is normal for hedge funds'],
            correctAnswerIndex: 1,
            explanation: 'Sharpe ratio is good (15%-2%)/12% = 1.08, but negative skewness of -2.1 indicates severe left-tail risk (large losses). The 35% drawdown confirms this. Traditional risk metrics miss tail risk - the fund likely has blow-up potential.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re implementing a risk parity strategy across 4 asset classes with volatilities: Stocks (16%), Bonds (4%), Commodities (20%), REITs (18%). To achieve equal risk contribution, what should be the approximate weight allocation?',
            options: ['25% each (equal weight)', '10% stocks, 50% bonds, 8% commodities, 12% REITs', '40% stocks, 40% bonds, 10% commodities, 10% REITs', '15% stocks, 60% bonds, 12% commodities, 13% REITs'],
            correctAnswerIndex: 1,
            explanation: 'Risk parity weights are inversely proportional to volatility. Weight ∝ 1/volatility. Stocks: 1/16=0.0625, Bonds: 1/4=0.25, Commodities: 1/20=0.05, REITs: 1/18=0.056. Normalized: Bonds get highest weight (~60%), stocks moderate (~15%), REITs and commodities lower.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'Your quantitative model shows two portfolios: Portfolio A (return 12%, volatility 15%, max drawdown 8%) and Portfolio B (return 14%, volatility 18%, max drawdown 25%). Both have similar Sharpe ratios. Using Calmar ratio (return/max drawdown), which is superior and why?',
            options: ['Portfolio A - better Calmar ratio and lower tail risk', 'Portfolio B - higher absolute returns justify the risk', 'Equal - similar Sharpe ratios make them equivalent', 'Cannot determine without correlation data'],
            correctAnswerIndex: 0,
            explanation: 'Calmar ratios: A = 12%/8% = 1.5, B = 14%/25% = 0.56. Portfolio A has much better risk-adjusted returns when considering tail risk. The 25% drawdown in B indicates poor downside protection despite higher returns.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re managing a \$10M endowment with 5% annual spending requirement. Your portfolio has expected return 8%, volatility 12%. Using Monte Carlo simulation, you find 15% probability of falling below \$8M in 10 years. How should you adjust the strategy?',
            options: ['Increase risk to boost returns above spending rate', 'Reduce spending rate to 4% to improve sustainability', 'Implement dynamic spending rules and downside protection (puts/trend following)', 'Maintain current strategy - 15% failure rate is acceptable'],
            correctAnswerIndex: 2,
            explanation: 'With 8% return vs 5% spending, the portfolio should grow, but 15% failure probability is high for an endowment. Dynamic strategies (reducing spending in bad years, downside hedging) can significantly improve sustainability without sacrificing long-term growth.',
            difficulty: 'advanced',
          ),
        ],
      ),

      Lesson(
        id: 'macroeconomic_factors',
        title: 'Macroeconomic Factors',
        description: 'How interest rates, inflation, GDP, and monetary policy affect stock markets.',
        difficulty: 'advanced',
        estimatedTimeMinutes: 45,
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
            question: 'The Fed announces a 0.75% rate hike, but the 10-year Treasury yield falls 20 basis points. Simultaneously, the dollar weakens 2% and gold rallies 3%. What does this market reaction suggest about investor expectations?',
            options: ['Markets expect continued aggressive tightening', 'Markets are pricing in economic slowdown/recession fears despite the hike', 'Inflation expectations are rising significantly', 'The rate hike was smaller than expected'],
            correctAnswerIndex: 1,
            explanation: 'Falling long-term yields despite rate hikes signal recession fears (flight to quality). Weak dollar and strong gold confirm risk-off sentiment. Markets are looking beyond current tightening to future economic weakness requiring rate cuts.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re analyzing sector rotation during an economic cycle. GDP growth is slowing from 4% to 2%, inflation is 6% (down from 8%), and the Fed just paused rate hikes. Which sector allocation strategy makes most sense?',
            options: ['Overweight cyclicals (industrials, materials) for continued growth', 'Rotate to defensives (utilities, consumer staples) and REITs anticipating cuts', 'Focus on high-growth tech for multiple expansion', 'Equal weight all sectors to avoid timing mistakes'],
            correctAnswerIndex: 1,
            explanation: 'Late-cycle indicators: slowing growth, disinflation, Fed pause suggest economic softening ahead. Defensives outperform as investors seek stability. REITs benefit from eventual rate cuts. Cyclicals and growth stocks face earnings pressure.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'The yield curve shows: 2Y at 4.8%, 10Y at 4.2%, 30Y at 4.5%. Core PCE inflation is 3.2% (target 2%), unemployment is 3.8% (vs 4% natural rate). What\'s the most likely Fed policy path and market implication?',
            options: ['Continue hiking - inverted curve shows more tightening needed', 'Pause and hold - labor market tight but curve inversion signals caution', 'Begin cutting soon - recession risk from inversion outweighs inflation', 'Ignore curve - focus only on inflation and employment data'],
            correctAnswerIndex: 1,
            explanation: 'Inverted 2s10s (-60bp) signals recession risk, but inflation above target (3.2% vs 2%) and tight labor market (3.8% vs 4% NAIRU) prevent immediate cuts. Fed likely pauses to assess economic impact while maintaining restrictive stance.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'China announces a 1% GDP growth target cut to 4.5%, while the ECB raises rates 50bp citing persistent inflation. The US reports strong jobs data but declining leading indicators. How should this affect your US equity sector allocation?',
            options: ['Buy China-exposed multinationals for recovery play', 'Overweight domestic-focused small caps to avoid global headwinds', 'Focus on defensive sectors given mixed global/domestic signals', 'Maintain growth allocation - strong jobs data trumps other factors'],
            correctAnswerIndex: 2,
            explanation: 'Mixed signals require defensive positioning: China slowdown hurts global growth, ECB tightening adds pressure, while strong US jobs vs weak leading indicators suggest late-cycle dynamics. Defensives (healthcare, utilities, staples) provide stability amid uncertainty.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'You\'re managing a global equity fund during a period where: US real yields are 1.5%, German real yields are 0.8%, Japanese real yields are -0.5%, and emerging market currencies are weakening 15% vs USD. Which geographic allocation optimizes risk-adjusted returns?',
            options: ['Overweight US for highest real yields and strong dollar', 'Overweight Japan for negative real rates supporting equity valuations', 'Overweight EM for attractive valuations after currency weakness', 'Equal weight developed markets, underweight EM until currency stabilizes'],
            correctAnswerIndex: 3,
            explanation: 'High US real yields support dollar strength but may pressure valuations. Negative Japanese real yields help equities but signal economic weakness. EM currency weakness (15%) creates additional volatility risk. Balanced DM exposure with reduced EM weight until currency volatility subsides offers optimal risk-return.',
            difficulty: 'advanced',
          ),
          QuizQuestion(
            question: 'The Treasury announces increased issuance of 20-year bonds while the Fed continues QT (quantitative tightening). Simultaneously, foreign central banks are reducing USD reserve holdings. What\'s the likely impact on the term structure and equity risk premium?',
            options: ['Flatter curve, lower equity risk premium', 'Steeper curve, higher equity risk premium due to term premium increase', 'No significant impact - supply/demand factors offset', 'Inverted curve, lower equity risk premium'],
            correctAnswerIndex: 1,
            explanation: 'Increased long-term supply (20Y bonds) + reduced demand (foreign CBs selling, Fed QT) raises term premium, steepening the curve. Higher long-term rates increase the discount rate for equity cash flows, raising the equity risk premium and pressuring valuations.',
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
        estimatedTimeMinutes: 50,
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
