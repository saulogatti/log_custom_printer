import 'package:log_custom_printer/src/domain/log_helpers/enum_logger_type.dart';
import 'package:log_custom_printer/src/domain/log_helpers/logger_enum.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_object.dart';
import 'package:log_custom_printer/src/domain/query/log_query.dart';

/// Applies type/date filters to log collections.
///
/// {@category Query}
class const LogFilterEngine() {
  /// Returns logs matching [query] criteria.
  List<LoggerObjectBase> apply(List<LoggerObjectBase> logs, LogQuery query) {
    final Set<EnumLoggerType>? filterTypes = query.types != null && query.types!.isNotEmpty ? query.types : null;
    final DateTime? start = query.start;
    final DateTime? end = query.end;

    if (filterTypes == null && start == null && end == null) return logs;
    assert(
      start == null || end == null || start.difference(end).isNegative,
      'Start date must be before end date',
    );
    return logs.where((log) {
      if (filterTypes != null && !filterTypes.contains(log.enumLoggerType)) {
        return false;
      }
      if (start != null && log.logCreationDate.isBefore(start)) return false;
      if (end != null && !log.logCreationDate.isBefore(end)) return false;
      return true;
    }).toList();
  }
}
