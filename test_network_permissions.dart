import 'dart:convert';
import 'dart:io';

void main() async {
  print('🔍 Testing Network Permissions...');
  
  try {
    // Test with the same HTTP client that Flutter uses
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 5);
    
    final request = await client.getUrl(
      Uri.parse('https://query1.finance.yahoo.com/v8/finance/chart/AAPL?interval=1d&range=1d')
    );
    request.headers.set('User-Agent', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36');
    
    final response = await request.close();
    
    if (response.statusCode == 200) {
      final responseBody = await response.transform(utf8.decoder).join();
      final data = json.decode(responseBody);
      
      print('✅ Network Permissions Working!');
      print('Status Code: ${response.statusCode}');
      
      final chart = data['chart'];
      if (chart != null && chart['result'] != null && chart['result'].isNotEmpty) {
        final result = chart['result'][0];
        final meta = result['meta'];
        
        if (meta != null) {
          print('📈 Live AAPL Data:');
          print('  Current Price: \$${meta['regularMarketPrice']}');
          print('  Previous Close: \$${meta['previousClose'] ?? meta['chartPreviousClose']}');
          print('  Volume: ${meta['regularMarketVolume']}');
          print('  Currency: ${meta['currency']}');
        }
      }
    } else {
      print('❌ API Error: Status ${response.statusCode}');
    }
    
    client.close();
    
  } catch (e) {
    print('❌ Network Permission Error: $e');
    print('\n💡 Possible Solutions:');
    print('1. Check that entitlements were applied correctly');
    print('2. Try rebuilding the app completely');
    print('3. Check macOS firewall settings');
    print('4. Verify internet connection');
  }
}
