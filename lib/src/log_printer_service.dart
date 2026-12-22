import 'package:get_it/get_it.dart';
import 'package:log_custom_printer/log_custom_printer.dart';

/// Resolves the registered [LogPrinterService] from get_it.
///
/// Used internally by [LoggerObjectBase.sendLog] to obtain the configured log service.
///
/// If [LogPrinterService] is not registered yet, a default simple printer is registered.
/// You should still call [registerLogPrinter] at app startup to keep behavior explicit and predictable.
///
/// {@category Core}
LogPrinterService getLogPrinterService() {
  final GetIt getIt = GetIt.instance;
  if (!getIt.isRegistered<LogPrinterService>()) {
    registerLogPrinter(const LogSimplePrint(), config: const ConfigLog(enableLog: true));
  }
  return getIt<LogPrinterService>();
}

/// Central service responsible for log output and storage flow.
///
/// Applies configuration rules and delegates to [LogPrinterBase] and
/// [LoggerPersistenceService].
///
/// {@category Core}
final class LogPrinterService(
  /// Configured printer strategy.
  final LogPrinterBase logPrinter, {

  /// Global enable/filter configuration.
  required final ConfigLog configLog,
  ILoggerCacheRepository? cacheRepository,
}) {
  /// Internal cache/persistence service.
  final LoggerPersistenceService _loggerPersistenceService = LoggerPersistenceService(
    loggerPersistenceService: cacheRepository ?? LoggerCacheRepositoryImpl(maxLogEntries: 100),
  );

  /// Exposes the persistence service linked to this instance.
  LoggerPersistenceService get cacheRepository => _loggerPersistenceService;

  /// Executes log processing.
  ///
  /// If config allows it, the log is cached and printed.
  /// Logs with `alwaysPrint` bypass normal filtering.
  void executePrint(LoggerObjectBase log) {
    if (configLog.enableLog &&
        (configLog.onlyClasses.isEmpty || configLog.onlyClasses.contains(log.runtimeType))) {
      cacheRepository.addLog(log);
      logPrinter.printLog(log);
    } else if (log.alwaysPrint) {
      cacheRepository.addLog(log);
      logPrinter.printLog(log);
    }
  }
}
