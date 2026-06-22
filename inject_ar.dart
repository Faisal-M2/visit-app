import 'dart:convert';
import 'dart:io';

void main() {
  final file = File('assets/translations/ar.json');
  final content = file.readAsStringSync();
  final data = json.decode(content);
  
  const encoder = JsonEncoder.withIndent('  ');
  file.writeAsStringSync(encoder.convert(data));
}
