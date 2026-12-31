// ignore_for_file: avoid_print, document_ignores

import 'package:log_custom_printer/log_custom_printer.dart';

class LogPrinter extends LogPrinterBase {
  @override
  void printLog(LoggerObjectBase log) {
    print('LogPrinter: $log');
  }
}

class LogRepository implements ILoggerCacheRepository {
  final List<LoggerObjectBase> logs = [];

  @override
  Future<void> addLog(LoggerObjectBase log) {
    logs.add(log);

    return Future.value();
  }

  @override
  Future<void> clearLogs() {
    logs.clear();
    return Future.value();
  }

  @override
  Future<void> clearLogsByType(EnumLoggerType type) {
    logs.removeWhere((log) => log.enumLoggerType == type);
    return Future.value();
  }

  @override
  Future<void> deleteLogById(int id) {
    logs.removeWhere((log) => log.idLog == id);
    return Future.value();
  }

  @override
  Future<List<LoggerObjectBase>> getAllLogs() {
    return Future.syncValue(logs);
  }

  @override
  Future<LoggerObjectBase?> getLogById(int id) {
    return Future.syncValue(logs.firstWhere((log) => log.idLog == id));
  }

  @override
  Future<List<LoggerObjectBase>> getLogsByType(EnumLoggerType type) {
    return Future.syncValue(logs.where((log) => log.enumLoggerType == type).toList());
  }

  @override
  int getMaxLogEntries() {
    return 100;
  }

  @override
  Future<void> importLogs(String content, ExportFormat format) {
    return Future.value();
  }
}
