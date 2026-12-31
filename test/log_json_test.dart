import 'dart:convert';

import 'package:log_custom_printer/log_custom_printer.dart';
import 'package:test/test.dart';

void main() {
  group('Teste de serialização e desserialização dos objetos', () {
    test('teste DebugLog', () {
      final log = DebugLog('Teste de log');
      final String jsonString = jsonEncode(log);
      expect(jsonString, isA<String>());
      expect(jsonString.length, greaterThan(0));
      final json = jsonDecode(jsonString);
      expect(json, isA<Map<String, dynamic>>());
      final debugLog = DebugLog.fromJson(json as Map<String, dynamic>);
      expect(debugLog.message, 'Teste de log');
    });
    test('WarningLog', () {
      final log = WarningLog('Teste de log');
      final String jsonString = jsonEncode(log);
      expect(jsonString, isA<String>());
      expect(jsonString.length, greaterThan(0));
      final json = jsonDecode(jsonString);
      expect(json, isA<Map<String, dynamic>>());
      final warningLog = WarningLog.fromJson(json as Map<String, dynamic>);
      expect(warningLog.message, 'Teste de log');
    });
    test('ErrorLog', () {
      final log = ErrorLog('Teste de log', StackTrace.current, object: Exception('Teste de erro'));
      final Map<String, dynamic> map = log.toJson();
      final String jsonString = jsonEncode(map);
      expect(jsonString, isA<String>());
      expect(jsonString.length, greaterThan(0));
      final json = jsonDecode(jsonString);
      expect(json, isA<Map<String, dynamic>>());
      final errorLog = ErrorLog.fromJson(json as Map<String, dynamic>);
      expect(errorLog.message, 'Teste de log');
      expect(errorLog.stackTrace, isA<StackTrace>());
      expect(errorLog.object, isA<String>());
    });
    test('InfoLog', () {
      final log = InfoLog('Teste de log');
      final String jsonString = jsonEncode(log);
      expect(jsonString, isA<String>());
      expect(jsonString.length, greaterThan(0));
      final json = jsonDecode(jsonString);
      expect(json, isA<Map<String, dynamic>>());
      final infoLog = InfoLog.fromJson(json as Map<String, dynamic>);
      expect(infoLog.message, 'Teste de log');
    });
    test('GroupType', () {
      final groupType = GroupType(name: 'Teste de grupo');
      final log = DebugLog('Teste de log');
      groupType.addLog(log);
      final String jsonString = jsonEncode(groupType);
      expect(jsonString, isA<String>());
      expect(jsonString.length, greaterThan(0));
      final json = jsonDecode(jsonString);
      expect(json, isA<Map<String, dynamic>>());
      final groupType2 = GroupType.fromJson(json as Map<String, dynamic>);
      expect(groupType2.name, 'Teste de grupo');
      expect(groupType2.mapLogs.length, 1);
      expect(groupType2.mapLogs[EnumLoggerType.debug]?.loggerEntries.first.message, 'Teste de log');
      expect(
        groupType2.mapLogs[EnumLoggerType.debug]?.loggerEntries.first.enumLoggerType,
        EnumLoggerType.debug,
      );
    });
  });
}
