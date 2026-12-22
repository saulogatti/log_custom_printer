import 'package:get_it/get_it.dart';
import 'package:log_custom_printer/src/config_log.dart';
import 'package:log_custom_printer/src/data/cache/logger_cache_repository_impl.dart';
import 'package:log_custom_printer/src/data/cache/logger_persistence_service.dart';
import 'package:log_custom_printer/src/domain/i_logger_cache_repository.dart';
import 'package:log_custom_printer/src/domain/log_printers/log_simple_print.dart';
import 'package:log_custom_printer/src/domain/log_printers/log_with_color_print.dart';
import 'package:log_custom_printer/src/log_printer_service.dart';

/// Returns the log printer service via [getLogPrinterService].
@Deprecated('Use getLogPrinterService() instead.')
LogPrinterService fetchLogPrinterService() => getLogPrinterService();

/// Registers a [LogPrinterBase] in get_it for dependency injection.
///
/// Call this during startup before any logging operation.
///
/// {@category Core}
LoggerPersistenceService registerLogPrinter(
  LogPrinterBase printer, {
  required ConfigLog config,
  ILoggerCacheRepository? cacheRepository,
  int maxLogsInCache = 100,
}) {
  final GetIt locator = GetIt.instance;
  if (locator.isRegistered<LogPrinterService>()) {
    locator.unregister<LogPrinterService>();
  }
  locator.registerSingleton<LogPrinterService>(
    LogPrinterService(
      printer,
      cacheRepository: cacheRepository ?? LoggerCacheRepositoryImpl(maxLogEntries: maxLogsInCache),
      configLog: config,
    ),
  );
  return locator<LogPrinterService>().cacheRepository;
}

/// Registers a color printer.
///
/// Convenience wrapper around [registerLogPrinter] with [LogWithColorPrint].
///
/// {@category Core}
LoggerPersistenceService registerLogPrinterColor({
  ConfigLog? config,
  int maxLogsInCache = 100,
  String? cacheFilePath,
}) {
  return registerLogPrinter(
    const LogWithColorPrint(),
    cacheRepository: LoggerCacheRepositoryImpl(
      maxLogEntries: maxLogsInCache,
      directoryToSave: cacheFilePath,
    ),
    config: config ?? const ConfigLog(),
  );
}

/// Registers a simple non-colored printer.
///
/// Convenience wrapper around [registerLogPrinter] with [LogSimplePrint].
///
/// {@category Core}
LoggerPersistenceService registerLogPrinterSimple({
  ConfigLog? config,
  int maxLogsInCache = 100,
  String? cacheFilePath,
}) {
  return registerLogPrinter(
    const LogSimplePrint(),
    cacheRepository: LoggerCacheRepositoryImpl(
      maxLogEntries: maxLogsInCache,
      directoryToSave: cacheFilePath,
    ),
    config: config ?? const ConfigLog(),
  );
}
