import 'dart:io';

import 'package:log_custom_printer/src/data/cache/logger_cache.dart';
import 'package:log_custom_printer/src/domain/log_helpers/enum_logger_type.dart';
import 'package:log_custom_printer/src/domain/log_helpers/log_exception.dart';
import 'package:log_custom_printer/src/domain/logs_object/debug_log.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_json_list_type.dart';
import 'package:test/test.dart';

void main() {
  late Directory tempDir;
  late LoggerCache cache;

  setUpAll(() async {
    tempDir = Directory('${Directory.current.path}/$directoryName/logger_cache_test2');
    if (!await tempDir.exists()) {
      await tempDir.create(recursive: true);
    }
    cache = LoggerCache(tempDir.path);
    await cache.futureInitialization.future;
  });

  tearDownAll(() async {
    await tempDir.delete(recursive: true);
  });
  group('Teste tipo arquivos', () {
    test('readAllLogs should return all persisted logs', () async {
      // 1. Create and write a log list
      final list = LoggerJsonListType(type: EnumLoggerType.debug);
      list.addLogger(DebugLog('Test message'));
      await cache.writeLogToFile('debug', list);

      // 2. Read all logs
      final Map<EnumLoggerType, LoggerJsonListType?>? allLogs = await cache.readAllLogs();

      // 3. Verify
      expect(allLogs, isNotNull);
      expect(allLogs!.length, equals(1));
      expect(allLogs.values.first!.loggerEntries.length, equals(1));
      expect(
        (allLogs.values.first!.loggerEntries.first as DebugLog).message,
        equals('Test message'),
      );
    });
    test('writeLogToFile should create a file with the correct extension', () async {
      final list = LoggerJsonListType(type: EnumLoggerType.debug);
      list.addLogger(DebugLog('Test message'));
      await cache.writeLogToFile('debug', list);

      final expectedFile = File(cache.getPathFileForTest('debug'));
      expect(await expectedFile.exists(), isTrue);
    });
    test('readAllLogs should return empty map if the directory does not exist', () async {
      final path = '${Directory.current.path}/$directoryName/logger_cache_test_never_exists';
      final cache = LoggerCache(path);
      await cache.futureInitialization.future;
      final Map<EnumLoggerType, LoggerJsonListType?>? allLogs = await cache.readAllLogs();
      expect(allLogs, isEmpty);
      await Directory(path).delete(recursive: true);
    });
    test('readAllLogs should delete file if cannot read it', () async {
      final path = '${Directory.current.path}/$directoryName/logger_cache_test_cannot_read';
      final cache = LoggerCache(path);
      await cache.futureInitialization.future;
      final file = File(cache.getPathFileForTest('debug'));
      await file.writeAsString('invalid json');
      await cache.readAllLogs();
      expect(await file.exists(), isFalse);
      await Directory(path).delete(recursive: true);
    });
    test('type in json was not found should throw an exception', () async {
      final path = '${Directory.current.path}/$directoryName/logger_cache_test_type_not_found';
      final cache = LoggerCache(path);
      await cache.futureInitialization.future;
      final file = File(cache.getPathFileForTest('debug'));
      await file.writeAsString('{"type": "invalid"}');
      cache.onError = (error, stackTrace) {
        expect(error, isA<LoggerTypeNotFoundException>());
      };
      await cache.readAllLogs();
      await Directory(path).delete(recursive: true);
    });
  });
}

String directoryName = 'logger_directory_test';
