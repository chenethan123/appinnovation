import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EconomicEvent {
  final String title;
  final String year;
  final String description;
  final String cause;
  final String marketImpact;
  final String lessonsLearned;
  final List<String> affectedSectors;
  final String severity; // 'Minor', 'Major', 'Severe'
  final String recoveryTime;

  EconomicEvent({
    required this.title,
    required this.year,
    required this.description,
    required this.cause,
    required this.marketImpact,
    required this.lessonsLearned,
    required this.affectedSectors,
    required this.severity,
    required this.recoveryTime,
  });
}

class EconomicHistoryScreen extends StatelessWidget {
  const EconomicHistoryScreen({super.key});

  static final List<EconomicEvent> _historicalEvents = [
    EconomicEvent(
      title: '2008 Financial Crisis',
      year: '2007-2009',
      description: 'Global financial meltdown triggered by subprime mortgage crisis and excessive risk-taking by financial institutions.',
      cause: 'Subprime mortgages, excessive leverage, deregulation, and complex financial derivatives (CDOs, MBS) that spread risk globally.',
      marketImpact: 'S&P 500 fell 57% from peak. Major banks collapsed (Lehman Brothers). Housing market crashed 30%+. Global recession.',
      lessonsLearned: 'Importance of financial regulation, risk management, and understanding interconnected global markets.',
      affectedSectors: ['Financial Services', 'Real Estate', 'Automotive', 'Retail'],
      severity: 'Severe',
      recoveryTime: '6 years to pre-crisis levels',
    ),
    EconomicEvent(
      title: 'Dot-Com Bubble Burst',
      year: '2000-2002',
      description: 'Technology stock bubble burst as internet companies with no profits were massively overvalued.',
      cause: 'Speculation on internet companies, venture capital excess, and irrational investor exuberance over "new economy" concepts.',
      marketImpact: 'NASDAQ fell 78% from peak. Many tech companies went bankrupt. \$5 trillion in market value lost.',
      lessonsLearned: 'Fundamentals matter. Revenue and profits are essential. Avoid speculation and herd mentality.',
      affectedSectors: ['Technology', 'Telecommunications', 'Media'],
      severity: 'Major',
      recoveryTime: '15 years for NASDAQ to recover',
    ),
    EconomicEvent(
      title: 'COVID-19 Pandemic',
      year: '2020-2022',
      description: 'Global pandemic caused economic shutdowns, supply chain disruptions, and unprecedented government stimulus.',
      cause: 'Virus outbreak led to lockdowns, travel restrictions, business closures, and massive economic uncertainty.',
      marketImpact: 'Initial 35% crash, then record recovery. Tech stocks soared. Travel/hospitality devastated. Inflation surged.',
      lessonsLearned: 'Markets can recover quickly with government support. Remote work accelerated tech adoption. Supply chains are fragile.',
      affectedSectors: ['Travel', 'Hospitality', 'Technology', 'Healthcare', 'E-commerce'],
      severity: 'Severe',
      recoveryTime: '5 months for initial recovery',
    ),
    EconomicEvent(
      title: 'Black Monday',
      year: '1987',
      description: 'Single-day stock market crash where Dow Jones fell 22.6% in one day.',
      cause: 'Program trading, portfolio insurance strategies, and market psychology created a feedback loop of selling.',
      marketImpact: 'Largest single-day percentage decline in Dow history. Global markets crashed simultaneously.',
      lessonsLearned: 'Automated trading can amplify volatility. Circuit breakers were implemented to prevent future crashes.',
      affectedSectors: ['All sectors affected equally'],
      severity: 'Major',
      recoveryTime: '2 years to recover',
    ),
    EconomicEvent(
      title: '1970s Stagflation',
      year: '1973-1982',
      description: 'Period of high inflation combined with economic stagnation and unemployment.',
      cause: 'Oil price shocks, Vietnam War spending, Nixon wage/price controls, and loose monetary policy.',
      marketImpact: 'Stocks performed poorly for decade. Gold and commodities soared. Real estate benefited from inflation.',
      lessonsLearned: 'Inflation erodes purchasing power. Commodities and real assets protect against inflation. Fed policy is crucial.',
      affectedSectors: ['Energy benefited', 'Technology hurt', 'Commodities soared'],
      severity: 'Major',
      recoveryTime: '10+ years of poor stock performance',
    ),
    EconomicEvent(
      title: 'Great Depression',
      year: '1929-1939',
      description: 'Worst economic downturn in modern history, starting with stock market crash of 1929.',
      cause: 'Stock speculation, bank failures, Smoot-Hawley tariffs, and deflationary monetary policy.',
      marketImpact: 'Stocks fell 89% from peak. 25% unemployment. Banks failed. International trade collapsed.',
      lessonsLearned: 'Importance of financial regulation, deposit insurance, and government intervention during crises.',
      affectedSectors: ['All sectors devastated', 'Agriculture especially hurt'],
      severity: 'Severe',
      recoveryTime: '25 years to fully recover',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Economic History'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Header with external links
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Learn from Market History',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Understanding past economic events helps predict future market behavior',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _launchUrl('https://www.federalreserve.gov/monetarypolicy/fomchistorical.htm'),
                          icon: const Icon(Icons.account_balance),
                          label: const Text('Fed History'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _launchUrl('https://www.macrotrends.net/2324/sp-500-historical-chart-data'),
                          icon: const Icon(Icons.show_chart),
                          label: const Text('S&P 500 Chart'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Timeline of events
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _historicalEvents.length,
              itemBuilder: (context, index) {
                return _buildEventCard(context, _historicalEvents[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, EconomicEvent event) {
    Color severityColor;
    switch (event.severity) {
      case 'Severe':
        severityColor = Colors.red;
        break;
      case 'Major':
        severityColor = Colors.orange;
        break;
      default:
        severityColor = Colors.yellow;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        leading: Container(
          width: 12,
          height: 60,
          decoration: BoxDecoration(
            color: severityColor,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        title: Text(
          event.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${event.year} • ${event.severity} Impact',
          style: TextStyle(
            color: severityColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailSection('Description', event.description),
                _buildDetailSection('Root Cause', event.cause),
                _buildDetailSection('Market Impact', event.marketImpact),
                _buildDetailSection('Lessons Learned', event.lessonsLearned),
                _buildDetailSection('Recovery Time', event.recoveryTime),
                
                const SizedBox(height: 12),
                Text(
                  'Affected Sectors',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: event.affectedSectors.map((sector) {
                    return Chip(
                      label: Text(sector),
                      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          content,
          style: const TextStyle(fontSize: 13),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      print('Could not launch $url');
    }
  }
}
