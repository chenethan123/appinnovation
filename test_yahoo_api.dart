import 'dart:convert';
import 'dart:io';

void main() async {
  print('Testing Yahoo Finance API...');
  
  try {
    // Test Yahoo Finance API directly
    final client = HttpClient();
    final request = await client.getUrl(
      Uri.parse('https://query1.finance.yahoo.com/v8/finance/chart/AAPL?interval=1d&range=1d')
    );
    final response = await request.close();
    
    if (response.statusCode == 200) {
      final responseBody = await response.transform(utf8.decoder).join();
      final data = json.decode(responseBody);
      
      print('✅ Yahoo Finance API Success!');
      print('Status Code: ${response.statusCode}');
      
      final chart = data['chart'];
      if (chart != null && chart['result'] != null && chart['result'].isNotEmpty) {
        final result = chart['result'][0];
        final meta = result['meta'];
        
        if (meta != null) {
          print('Symbol: ${meta['symbol']}');
          print('Current Price: \$${meta['regularMarketPrice']}');
          print('Previous Close: \$${meta['previousClose']}');
          
          final change = meta['regularMarketPrice'] - meta['previousClose'];
          final changePercent = (change / meta['previousClose']) * 100;
          
          print('Change: \$${change.toStringAsFixed(2)} (${changePercent.toStringAsFixed(2)}%)');
          print('Volume: ${meta['regularMarketVolume']}');
        }
      }
    } else {
      print('❌ API Error: Status ${response.statusCode}');
    }
    
    client.close();
  } catch (e) {
    print('❌ Connection Error: $e');
    print('\n🔧 To fix this on macOS:');
    print('1. Go to System Preferences > Security & Privacy > Privacy');
    print('2. Select "Full Disk Access" or "Developer Tools"');
    print('3. Add Terminal or your IDE to the allowed apps');
    print('4. Or run: sudo spctl --master-disable (temporarily)');
    print('\n📱 Alternative: The app will use realistic mock data instead');
  }
}
