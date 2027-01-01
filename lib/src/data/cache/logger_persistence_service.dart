import 'dart:async';

import 'package:log_custom_printer/src/domain/i_logger_cache_repository.dart';
import 'package:log_custom_printer/src/domain/log_helpers/enum_logger_type.dart';
import 'package:log_custom_printer/src/domain/logs_object/group_type.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_object.dart';
import 'package:log_custom_printer/src/domain/query/log_filter_engine.dart';
import 'package:log_custom_printer/src/domain/query/log_query.dart';
import 'package:log_custom_printer/src/domain/query/log_sort_engine.dart';

/// Service for log persistence and query operations.
///
/// {@category Utilities}
final class LoggerPersistenceService({
  required final ILoggerCacheRepository loggerPersistenceService,

  /// Log filtering engine.
  final LogFilterEngine _filterEngine = const LogFilterEngine(),

  /// Log sorting engine.
  final LogSortEngine _sortEngine = const LogSortEngine(),
}) {
  /// Stream controller for logs.
  final StreamController<LoggerObjectBase> _logStreamController =
      StreamController<LoggerObjectBase>();

  /// Stream of logs.
  Stream<LoggerObjectBase> get logStream => _logStreamController.stream;

  /// Adds a log entry.
  Future<void> addLog(LoggerObjectBase log) async {
    await loggerPersistenceService.addLog(log);
    if (_logStreamController.hasListener) {
      _logStreamController.add(log);
    }
  }

  /// Clears all log entries.
  Future<void> clearLogs() async {
    await loggerPersistenceService.clearLogs();
  }

  /// Clears log entries by [type].
  Future<void> clearLogsByType(EnumLoggerType type) async {
    await loggerPersistenceService.clearLogsByType(type);
  }

  /// Close the log stream.
  void closeLogStream() {
    _logStreamController.close();
  }

  /// Deletes a log entry by ID.
  Future<void> deleteLogById(int id) async {
    await loggerPersistenceService.deleteLogById(id);
  }

  /// Returns all stored logs.
  Future<List<LoggerObjectBase>> getAllLogs() async {
    final logs = await loggerPersistenceService.getAllLogs();
    return logs;
  }

  /// Returns a list of group types.
  Future<Map<String, GroupType>> getGroupTypes() async {
    final allLogs = await loggerPersistenceService.getAllLogs();
    allLogs.removeWhere((log) => log.tag == null);
    // Group oldest first: each group prepends new entries and evicts the last
    // one on overflow, so feeding newest first (the repository order) would
    // discard the newest logs when the stored entries exceed the current
    // limit, e.g. after reopening persisted logs with a smaller
    // maxLogEntries. The index tie-break keeps the repository's
    // newest-first order for logs sharing a creation date.
    final indexedLogs = allLogs.indexed.toList()
      ..sort((a, b) {
        final byDate = a.$2.logCreationDate.compareTo(b.$2.logCreationDate);
        return byDate != 0 ? byDate : b.$1.compareTo(a.$1);
      });
    final Map<String, GroupType> groupTypes = {};
    for (final log in indexedLogs.map((entry) => entry.$2)) {
      final tag = log.tag!.toUpperCase();
      groupTypes.putIfAbsent(tag, () => GroupType(name: tag));
      groupTypes[log.tag!.toUpperCase()]!.addLog(log, loggerPersistenceService.getMaxLogEntries());
    }
    for (final groupType in groupTypes.values) {
      // Sort the group by log creation date, newest first.
      // This is to ensure that the logs are displayed in the correct order.
      groupType.applySort();
    }
    return groupTypes;
  }

  /// Returns a log entry by ID.
  Future<LoggerObjectBase?> getLogById(int id) async {
    return await loggerPersistenceService.getLogById(id);
  }

  /// Returns logs filtered by [type].
  Future<List<LoggerObjectBase>> getLogsByType(EnumLoggerType type) async {
    final logs = await loggerPersistenceService.getLogsByType(type);
    return logs;
  }

  /// Applies query pipeline: get all -> filter -> sort.
  Future<List<LoggerObjectBase>> queryLogs(LogQuery query) async {
    final allLogs = await getAllLogs();
    final filtered = _filterEngine.apply(allLogs, query);
    return _sortEngine.apply(filtered, query);
  }

  /// Searches logs by creation date range.
  Future<List<LoggerObjectBase>> searchLogByCreated({
    required DateTime start,
    required DateTime end,
  }) async {
    final allLogs = await loggerPersistenceService.getAllLogs();
    return allLogs
        .where((log) => !log.logCreationDate.isBefore(start) && log.logCreationDate.isBefore(end))
        .toList();
  }

  /// Searches logs by source runtime type.
  Future<List<LoggerObjectBase>> searchLogByRuntimeType(String runtimeType) async {
    final allLogs = await loggerPersistenceService.getAllLogs();
    return allLogs.where((log) => log.className == runtimeType).toList();
  }

  /// Searches logs by tag.
  /// [tag] is the tag to search for.
  /// Returns a list of logs that match the tag.
  Future<List<LoggerObjectBase>> searchLogByTag(String tag) async {
    final allLogs = await loggerPersistenceService.getAllLogs();
    final tagRegex = RegExp(r'\b' + RegExp.escape(tag) + r'\b');
    return allLogs.where((log) => tagRegex.hasMatch(log.tag ?? '')).toList();
  }
}
