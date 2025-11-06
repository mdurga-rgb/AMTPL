import 'dart:io';
import 'package:amtpl/config/api_config.dart';

void main() {
  print('🔧 Generating network_security_config.xml from ApiConfig...');
  
  final config = ApiConfig.generateNetworkSecurityConfig();
  final file = File('android/app/src/main/res/xml/network_security_config.xml');
  
  // Ensure directory exists
  file.parent.createSync(recursive: true);
  
  // Write the generated config
  file.writeAsStringSync(config);
  
  print('✅ Generated network_security_config.xml from ApiConfig');
  print('📍 API Host: ${ApiConfig.host}');
  print('🔒 Protocol: ${ApiConfig.protocol}');
  print('🔓 Cleartext allowed: ${!ApiConfig.isSecure}');
  print('');
  print('💡 To change API endpoint, update lib/config/api_config.dart baseUrl');
  print('💡 Then run: dart tool/generate_network_config.dart');
}
