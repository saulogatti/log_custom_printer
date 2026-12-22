import 'dart:developer' as dev show log;

import 'package:log_custom_printer/src/domain/logs_object/logger_object.dart';
import 'package:log_custom_printer/src/log_custom_printer_base.dart';

/// ANSI color-aware printer implementation.
///
/// {@category Printers}
class const LogWithColorPrint() extends LogPrinterBase {
  /// Prints formatted log block using `dart:developer.log`.
  @override
  void printLog(LoggerObjectBase log) {
    final String separator = log.getColor().call('=-=-=-=-=-=-=-=-=-=-=--==-=-=-=-=-=-=-=-=-=-=-=-=-=-');

    final String start = log.getStartLog();
    final messageLog = <String>[' ', separator];
    messageLog.add(log.getMessage());
    messageLog.add(separator);

    final String logFormated = messageLog.join('\n');

    dev.log(logFormated, name: start);
  }
}
