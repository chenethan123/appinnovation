import '../models/lesson.dart';

class LessonService {
  static List<Lesson> getAllLessons() {
    return [
      // Stock Market Basics
      Lesson(
        id: 'basics_1',
        title: 'What are Stocks?',
        description: 'Learn the fundamentals of stocks and how companies raise capital',
        difficulty: LessonDifficulty.beginner,
        estimatedMinutes: 12,
        category: 'Stock Market Basics',
        content: [
          'Welcome to the world of stock investing! A stock represents a piece of ownership in a company. When you buy stock, you literally become a part-owner of that business.',
          'Think of it like this: If Apple has 1 billion shares outstanding and you own 100 shares, you own 0.00001% of Apple. You\'re entitled to that percentage of the company\'s profits and assets.',
          'Companies issue stocks to raise capital (money) for various purposes: expanding operations, developing new products, paying off debt, or acquiring other companies.',
          'When a company "goes public" through an IPO (Initial Public Offering), it sells shares to the public for the first time. This is how private companies become publicly traded.',
          'Stock prices fluctuate constantly during market hours (9:30 AM - 4:00 PM ET) based on supply and demand. More buyers than sellers = price goes up. More sellers than buyers = price goes down.',
          'Company performance directly affects stock price. Good earnings reports, new product launches, or positive news typically drive prices higher.',
          'External factors also matter: economic conditions, political events, industry trends, and even social media sentiment can move stock prices.',
          'There are two main types of stocks: Common stock gives you voting rights in company decisions. Preferred stock gives you priority for dividends but usually no voting rights.',
          'Stockholders make money in two ways: Capital appreciation (stock price increases) and dividends (regular cash payments from profitable companies).',
          'Example: If you buy Apple stock at \$200 and it rises to \$220, you made \$20 per share in capital appreciation. If Apple also pays a \$1 quarterly dividend, that\'s additional income.',
          'Remember: Stock ownership means you share in both the company\'s successes AND failures. Prices can go down as well as up.',
          'The stock market is essentially a giant auction where millions of investors are constantly buying and selling based on their beliefs about companies\' future prospects.',
        ],
        keyPoints: [
          'Stocks = ownership shares in companies',
          'Prices change based on supply/demand and company performance',
          'Two profit sources: price increases and dividends',
          'Common vs Preferred stock have different rights',
        ],
      ),
      
      Lesson(
        id: 'basics_2',
        title: 'Understanding Market Cap',
        description: 'Learn how to evaluate company size and value in the stock market',
        difficulty: LessonDifficulty.beginner,
        estimatedMinutes: 7,
        category: 'Stock Market Basics',
        content: [
          'Market capitalization (market cap) = Stock price × Number of outstanding shares',
          'Large-cap: Over \$10 billion (Apple, Microsoft) - Generally more stable',
          'Mid-cap: \$2-10 billion - Balance of growth and stability',
          'Small-cap: Under \$2 billion - Higher growth potential but more volatile',
          'Market cap helps investors understand company size and risk level.',
        ],
        keyPoints: [
          'Market cap = price × shares outstanding',
          'Large-cap = more stable, small-cap = more growth potential',
          'Use market cap to assess investment risk',
        ],
      ),

      Lesson(
        id: 'basics_3',
        title: 'Bull vs Bear Markets',
        description: 'Understand market cycles and investor sentiment',
        difficulty: LessonDifficulty.intermediate,
        estimatedMinutes: 8,
        category: 'Stock Market Basics',
        content: [
          'Bull Market: Period of rising stock prices, typically 20%+ increase from recent lows',
          'Bear Market: Period of falling stock prices, typically 20%+ decline from recent highs',
          'Bull markets are driven by economic growth, low unemployment, and investor optimism',
          'Bear markets occur during recessions, high inflation, or economic uncertainty',
          'Average bull market lasts 2.7 years, average bear market lasts 9.6 months',
          'Smart investors prepare for both market conditions with diversified strategies',
        ],
        keyPoints: [
          'Bull = rising prices (optimism), Bear = falling prices (pessimism)',
          'Bull markets last longer than bear markets',
          'Both are normal parts of market cycles',
        ],
      ),

      // Political Impact
      Lesson(
        id: 'politics_1',
        title: 'How Elections Affect Markets',
        description: 'Learn how political changes impact stock prices and sectors',
        difficulty: LessonDifficulty.intermediate,
        estimatedMinutes: 10,
        category: 'Political Impact',
        content: [
          'Markets generally prefer predictability and stability in government policies',
          'Different political parties favor different sectors (Democrats: renewable energy, Republicans: oil/gas)',
          'Election uncertainty often causes short-term volatility, but markets usually stabilize post-election',
          'Policy promises during campaigns can move specific sector stocks before implementation',
          'Historical data shows markets perform well under both parties long-term',
          'Focus on policy specifics rather than party affiliation for investment decisions',
        ],
        keyPoints: [
          'Markets prefer policy predictability',
          'Different parties favor different sectors',
          'Short-term volatility, long-term stability',
        ],
      ),

      Lesson(
        id: 'politics_2',
        title: 'Understanding Tariffs and Trade Wars',
        description: 'Deep dive into how trade policies reshape global markets and supply chains',
        difficulty: LessonDifficulty.advanced,
        estimatedMinutes: 25,
        category: 'Political Impact',
        content: [
          'Tariffs are government-imposed taxes on imported goods, designed to make foreign products more expensive and protect domestic industries. They\'re a key tool in international trade policy.',
          'When President Trump imposed 25% tariffs on Chinese goods in 2018-2019, it directly impacted companies like Apple, which manufactures most products in China. Apple\'s costs increased significantly.',
          'Let\'s examine Apple\'s case study: Before tariffs, an iPhone cost Apple ~\$400 to manufacture in China. With 25% tariffs, that same phone would cost \$500 to import, forcing Apple to either raise prices or accept lower profits.',
          'Apple responded by: 1) Requesting tariff exemptions for specific components, 2) Diversifying manufacturing to Vietnam and India, 3) Absorbing some costs to maintain competitive pricing.',
          'Retaliatory tariffs create a domino effect. When the US imposed tariffs on China, China retaliated with tariffs on US agricultural products, hurting companies like John Deere and Caterpillar that export farming equipment.',
          'Boeing faced a double hit: US-China trade tensions reduced aircraft orders from Chinese airlines, while Airbus (European competitor) gained market share in China.',
          'Supply chain complexity matters enormously. A "Made in USA" car might still use Chinese steel, Mexican parts, and Canadian aluminum - all subject to different tariff rates.',
          'Currency effects amplify tariff impacts. Trade wars often weaken the targeted country\'s currency, making their exports cheaper and partially offsetting tariff costs.',
          'Some domestic companies benefit significantly from tariffs. US steel companies like Nucor saw stock prices rise 40%+ when steel tariffs were announced, as they gained competitive advantage.',
          'Tariff uncertainty is often worse than the tariffs themselves. Companies delay investments and expansion when they can\'t predict future trade costs.',
          'Modern trade wars use targeted "smart" tariffs on specific high-tech products rather than broad-based tariffs, making analysis more complex.',
          'Investors must analyze: 1) Company\'s supply chain exposure, 2) Ability to pass costs to consumers, 3) Alternative sourcing options, 4) Competitive positioning vs domestic rivals.',
          'Historical lesson: The Smoot-Hawley Tariff Act of 1930 worsened the Great Depression by triggering global trade wars. Modern policymakers are more cautious about broad tariffs.',
          'Geopolitical considerations now drive trade policy as much as economics. US-China tech competition involves national security concerns beyond pure trade.',
          'Investment strategy: Diversify across regions and supply chains. Companies with flexible, multi-country operations handle trade disruptions better than those dependent on single countries.',
        ],
        keyPoints: [
          'Tariffs increase costs for companies with foreign supply chains',
          'Retaliation creates complex global impacts',
          'Some domestic companies benefit while others suffer',
          'Supply chain flexibility is crucial for resilience',
          'Currency effects can amplify or offset tariff impacts',
        ],
      ),

      // Economic Indicators
      Lesson(
        id: 'economics_1',
        title: 'Federal Reserve and Interest Rates',
        description: 'How Fed decisions impact different types of stocks and sectors',
        difficulty: LessonDifficulty.intermediate,
        estimatedMinutes: 9,
        category: 'Economic Indicators',
        content: [
          'The Federal Reserve sets interest rates to control inflation and economic growth',
          'Lower rates make borrowing cheaper, benefiting growth stocks and real estate',
          'Higher rates make bonds more attractive, often hurting stock prices',
          'Bank stocks typically benefit from higher rates (better lending margins)',
          'Tech and growth stocks are more sensitive to rate changes than value stocks',
          'Fed meetings happen 8 times per year and are closely watched by investors',
        ],
        keyPoints: [
          'Fed controls interest rates to manage economy',
          'Lower rates = good for growth stocks',
          'Higher rates = good for banks, challenging for tech',
        ],
      ),

      Lesson(
        id: 'economics_2',
        title: 'Inflation and Market Effects',
        description: 'Deep analysis of how inflation reshapes markets and investment strategies',
        difficulty: LessonDifficulty.advanced,
        estimatedMinutes: 30,
        category: 'Economic Indicators',
        content: [
          'Inflation is the sustained increase in prices of goods and services over time. It erodes purchasing power - \$100 today buys less than \$100 did last year.',
          'The Federal Reserve targets 2% annual inflation as healthy for economic growth. Below 2% suggests weak demand; above 4% becomes problematic for consumers and businesses.',
          'Inflation affects different sectors dramatically differently. Let\'s analyze the winners and losers during the 2021-2022 inflation surge when CPI reached 9.1%.',
          'Energy sector winners: ExxonMobil stock rose 80% in 2022 as oil prices soared. Energy companies benefit because their product prices rise faster than their costs.',
          'Real estate benefits: Property values and rents increase with inflation. REITs (Real Estate Investment Trusts) like Realty Income saw strong performance.',
          'Commodity companies thrive: Agricultural companies like Archer Daniels Midland benefit as food prices rise. Mining companies profit from higher metal prices.',
          'Technology sector struggles: High-growth companies like Netflix, Meta, and Tesla saw massive declines. Growth stocks are valued on future earnings, which inflation makes less valuable.',
          'Why tech suffers: 1) Higher interest rates reduce present value of future profits, 2) Consumers cut discretionary spending on tech products, 3) Higher costs for talent and infrastructure.',
          'Companies with pricing power outperform during inflation. Coca-Cola can raise Coke prices without losing many customers. Apple can increase iPhone prices because of brand loyalty.',
          'Companies without pricing power struggle: Walmart must keep prices low to compete, squeezing margins when costs rise. Airlines face higher fuel costs but limited ability to raise fares.',
          'Debt dynamics matter: Companies with fixed-rate debt benefit (they pay back with cheaper dollars). Companies needing new financing face higher borrowing costs.',
          'International exposure affects inflation impact: Companies earning revenue abroad benefit if foreign currencies strengthen against the dollar during US inflation.',
          'Consumer behavior shifts during inflation: People buy necessities (food, utilities) but delay big purchases (cars, homes). This creates sector rotation in stock performance.',
          'Historical patterns: 1970s stagflation devastated growth stocks but benefited commodities. 1980s Volcker shock crushed all stocks initially but led to decades of low inflation.',
          'Investment strategies for inflation: 1) TIPS bonds, 2) Commodity ETFs, 3) Value stocks over growth, 4) International diversification, 5) Real estate exposure.',
          'Modern twist: Technology may be deflationary long-term (automation reduces costs) while climate change may be inflationary (extreme weather affects food/energy).',
        ],
        keyPoints: [
          'Inflation benefits energy, commodities, real estate sectors',
          'Technology and growth stocks typically underperform',
          'Companies with pricing power maintain margins better',
          'Fixed-rate debt becomes cheaper to repay',
          'Consumer spending shifts from discretionary to necessities',
        ],
      ),

      // Risk Management
      Lesson(
        id: 'risk_1',
        title: 'Diversification Strategies',
        description: 'Learn how to spread risk across different investments',
        difficulty: LessonDifficulty.beginner,
        estimatedMinutes: 6,
        category: 'Risk Management',
        content: [
          'Diversification means spreading investments across different assets to reduce risk',
          'Don\'t put all your money in one stock or sector - "Don\'t put all eggs in one basket"',
          'Diversify across: sectors (tech, healthcare, finance), geography (US, international), asset classes (stocks, bonds)',
          'Index funds and ETFs provide instant diversification across hundreds of stocks',
          'Correlation matters: choose investments that don\'t all move in the same direction',
          'Rebalance periodically to maintain your target allocation',
        ],
        keyPoints: [
          'Spread investments to reduce risk',
          'Diversify across sectors, geography, asset classes',
          'Index funds provide easy diversification',
        ],
      ),

      Lesson(
        id: 'risk_2',
        title: 'Stop-Loss Orders',
        description: 'Protect your investments with automatic selling strategies',
        difficulty: LessonDifficulty.intermediate,
        estimatedMinutes: 8,
        category: 'Risk Management',
        content: [
          'A stop-loss order automatically sells your stock when it reaches a predetermined price',
          'Helps limit losses during market downturns without emotional decision-making',
          'Trailing stop-loss moves up with the stock price, locking in gains',
          'Set stop-losses at 10-20% below purchase price for most stocks',
          'Be careful of "stop-loss hunting" where prices briefly dip to trigger stops',
          'Not suitable for all strategies - long-term investors may prefer to hold through volatility',
        ],
        keyPoints: [
          'Automatic selling at predetermined price',
          'Limits losses without emotions',
          'Set 10-20% below purchase price',
        ],
      ),
    ];
  }

  static List<Lesson> getLessonsByCategory(String category) {
    return getAllLessons().where((lesson) => lesson.category == category).toList();
  }

  static Lesson? getLessonById(String id) {
    try {
      return getAllLessons().firstWhere((lesson) => lesson.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<String> getCategories() {
    return getAllLessons().map((lesson) => lesson.category).toSet().toList();
  }
}
