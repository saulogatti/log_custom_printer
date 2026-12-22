import 'package:log_custom_printer/src/data/cache/logger_cache.dart';
import 'package:log_custom_printer/src/data/file_utils/file_manager_type.dart';
import 'package:log_custom_printer/src/domain/i_logger_cache_repository.dart';
import 'package:log_custom_printer/src/domain/log_helpers/enum_logger_type.dart';
import 'package:log_custom_printer/src/domain/log_helpers/logger_enum.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_json_list_type.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_object.dart';

/// Default [ILoggerCacheRepository] implementation with in-memory and optional file storage.
///
/// {@category Utilities}
final class LoggerCacheRepositoryImpl({
  /// Maximum number of entries per log type.
  required final int maxLogEntries,

  /// Optional base directory for file persistence.
  final String? directoryToSave,
}) implements ILoggerCacheRepository {
  this {
    if (directoryToSave != null) {
      _loggerCache = LoggerCache(directoryToSave!, fileManagerType: FileManager());
      _futureInitialization = _initialize();
    }
  }

  /// File cache manager.
  LoggerCache? _loggerCache;

  /// In-memory map of logs by type.
  final Map<EnumLoggerType, LoggerJsonListType?> _loggerJsonList = {};

  /// Tracks persistent cache initialization.
  Future<void>? _futureInitialization;

  /// Adds [log] to memory cache and optionally persists to disk.
  @override
  Future<void> addLog(LoggerObjectBase log) async {
    await _futureInitialization;
    LoggerJsonListType? loggerList = _loggerJsonList[log.enumLoggerType];
    if (loggerList == null) {
      loggerList = LoggerJsonListType(
        type: log.enumLoggerType,
        valueMaxNumberOfEntries: maxLogEntries,
      );
      _loggerJsonList[log.enumLoggerType] = loggerList;
    }
    loggerList.addLogger(log);
    if (_loggerCache != null) {
      await _futureInitialization;
      await _loggerCache!.writeLogToFile(log.enumLoggerType.name, loggerList);
    }
  }

  /// Clears all logs from memory and disk (when enabled).
  @override
  Future<void> clearLogs() async {
    await _futureInitialization;
    _loggerJsonList.clear();

    await _loggerCache?.clearAll();
  }

  /// Clears logs only for [type].
  @override
  Future<void> clearLogsByType(EnumLoggerType type) async {
    await _futureInitialization;
    _loggerJsonList.remove(type);

    await _loggerCache?.clearLogByType(type.name);
  }

  @override
  Future<void> deleteLogById(int id) async {
    await _futureInitialization;
    for (final LoggerJsonListType? loggerList in _loggerJsonList.values) {
      loggerList?.removeById(id);
    }
  }

  @override
  Future<List<LoggerObjectBase>> getAllLogs() async {
    await _futureInitialization;
    final allLogs = <LoggerObjectBase>[];
    for (final LoggerJsonListType? loggerList in _loggerJsonList.values) {
      if (loggerList != null) {
        allLogs.addAll(loggerList.loggerEntries);
      }
    }
    return allLogs;
  }

  @override
  Future<LoggerObjectBase?> getLogById(int id) async {
    await _futureInitialization;

    LoggerObjectBase? logger;
    for (final LoggerJsonListType? loggerList in _loggerJsonList.values) {
      final int? index = loggerList?.loggerEntries.indexWhere(
        (LoggerObjectBase logger) => logger.idLog == id,
      );
      if (index != null && index >= 0) {
        logger = loggerList!.loggerEntries[index];
        break;
      }
    }
    return logger;
  }

  /// Returns logs only for [type].
  @override
  Future<List<LoggerObjectBase>> getLogsByType(EnumLoggerType type) async {
    await _futureInitialization;
    final LoggerJsonListType? loggerList = _loggerJsonList[type];
    if (loggerList != null) {
      return loggerList.loggerEntries;
    }
    return [];
  }

  /// Maximum number of entries per log type.
  @override
  int getMaxLogEntries() => maxLogEntries;

  /// Imports logs from raw content.
  @override
  Future<void> importLogs(String content, ExportFormat format) {
    throw UnimplementedError();
  }

  /// Loads persisted logs from disk into memory.
  Future<void> _initialize() async {
    if (_loggerCache != null && !_loggerCache!.futureInitialization.isCompleted) {
      await _loggerCache!.futureInitialization.future;
      final Map<EnumLoggerType, LoggerJsonListType?>? allLogs = await _loggerCache!.readAllLogs();
      if (allLogs != null) {
        // readAllLogs already returns each list newest first.
        _loggerJsonList.addAll(allLogs);
      }
    }
  }
}
