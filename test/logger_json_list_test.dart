// Unit tests for JSON list related helpers
// This file provides basic tests to validate JSON encoding/decoding

import 'dart:convert';
import 'dart:io';

import 'package:log_custom_printer/log_custom_printer.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_json_list_type.dart';
import 'package:test/test.dart';

import 'data_logs/jsons_mocks.dart';

void main() {
  setUpAll(() {
    final fileWarning = File('test/data_logs/warning.json');
    final fileDebug = File('test/data_logs/debug.json');
    final fileInfo = File('test/data_logs/info.json');
    final fileError = File('test/data_logs/error.json');
    fileWarning.writeAsStringSync(jsonEncode(jsonTestWarning));
    fileDebug.writeAsStringSync(jsonEncode(jsonTestDebug));
    fileInfo.writeAsStringSync(jsonEncode(jsonTestInfo));
    fileError.writeAsStringSync(jsonEncode(jsonTestError));
 
    // Setup code if needed before each test test\data_logs\debug.json
  });
  tearDownAll(() {
    final fileWarning = File('test/data_logs/warning.json');
    final fileDebug = File('test/data_logs/debug.json');
    final fileInfo = File('test/data_logs/info.json');
    final fileError = File('test/data_logs/error.json');
    fileWarning.deleteSync();
    fileDebug.deleteSync();
    fileInfo.deleteSync();
    fileError.deleteSync();
   
  });
  group('LoggerJsonListType', () {
    test('decodes JSON WarningLog', () {
      final file = File('test/data_logs/warning.json');
      expect(file.existsSync(), isTrue);
      final String dataStr = file.readAsStringSync();
      final Object? jsonTestWarning = jsonDecode(dataStr);
      final decoded = jsonTestWarning;

      expect(decoded, isA<Map<String, dynamic>>());
      final loggerJsonList = LoggerJsonListType.fromJson(decoded! as Map<String, dynamic>);
      expect(loggerJsonList.loggerEntries.length, greaterThan(0));
      expect(loggerJsonList.loggerEntries.first, isA<WarningLog>());
    });
    test('decodes JSON DebugLog', () {
      final file = File('test/data_logs/debug.json');
      expect(file.existsSync(), isTrue);
      final String dataStr = file.readAsStringSync();
      final Object? jsonTestDebug = jsonDecode(dataStr);
      final decoded = jsonTestDebug;

      expect(decoded, isA<Map<String, dynamic>>());
      final loggerJsonList = LoggerJsonListType.fromJson(decoded! as Map<String, dynamic>);
      expect(loggerJsonList.loggerEntries.length, greaterThan(0));
      expect(loggerJsonList.loggerEntries.first, isA<DebugLog>());
    });
    test('decodes JSON InfoLog', () {
      final file = File('test/data_logs/info.json');
      expect(file.existsSync(), isTrue);
      final String dataStr = file.readAsStringSync();
      final Object? jsonTestInfo = jsonDecode(dataStr);

      final decoded = jsonTestInfo;

      expect(decoded, isA<Map<String, dynamic>>());
      final loggerJsonList = LoggerJsonListType.fromJson(decoded! as Map<String, dynamic>);
      expect(loggerJsonList.loggerEntries.length, greaterThan(0));
      expect(loggerJsonList.loggerEntries.first, isA<InfoLog>());
    });
    test('decodes JSON ErrorLog', () {
      final file = File('test/data_logs/error.json');
      expect(file.existsSync(), isTrue);
      final String dataStr = file.readAsStringSync();
      final Object? jsonTestError = jsonDecode(dataStr);
      final decoded = jsonTestError;
      // final decoded = jsonDecode(jsonStr);

      expect(decoded, isA<Map<String, dynamic>>());
      final loggerJsonList = LoggerJsonListType.fromJson(decoded! as Map<String, dynamic>);
      expect(loggerJsonList.loggerEntries.length, greaterThan(0));
      expect(loggerJsonList.loggerEntries.first, isA<ErrorLog>());
    });

    test('keeps the newest entries first and trims when capacity is exceeded', () {
      final loggerJsonList = LoggerJsonListType(type: EnumLoggerType.debug);

      for (var i = 0; i < 105; i++) {
        loggerJsonList.addLogger(DebugLog('log-$i'));
      }

      expect(loggerJsonList.loggerEntries.length, equals(100));
      expect((loggerJsonList.loggerEntries.first as DebugLog).message, equals('log-104'));
      expect((loggerJsonList.loggerEntries.last as DebugLog).message, equals('log-5'));
    });
  });
}
