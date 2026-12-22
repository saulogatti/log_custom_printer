import 'package:log_custom_printer/src/domain/log_helpers/enum_logger_type.dart';
import 'package:log_custom_printer/src/domain/log_helpers/logger_enum.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_object.dart';
import 'package:log_custom_printer/src/domain/query/log_query.dart';

/// Sorts logs using [LogQuery] parameters.
///
/// {@category Query}
class const LogSortEngine() {
  static const Map<EnumLoggerType, int> _severityIndex = {
    EnumLoggerType.debug: 0,
    EnumLoggerType.info: 1,
    EnumLoggerType.warning: 2,
    EnumLoggerType.error: 3,
  };

  /// Returns a sorted copy based on [query].
  List<LoggerObjectBase> apply(List<LoggerObjectBase> logs, LogQuery query) {
    if (query.sortField == null) return logs;
    final LogSortField sortField = query.sortField!;
    final sorted = List<LoggerObjectBase>.from(logs);
    sorted.sort((a, b) {
      final int primary;
      switch (sortField) {
        case LogSortField.date:
          primary = a.logCreationDate.compareTo(b.logCreationDate);
        case LogSortField.type:
          final int aSeverity = _severityIndex[a.enumLoggerType] ?? 0;
          final int bSeverity = _severityIndex[b.enumLoggerType] ?? 0;
          final int typeCmp = aSeverity.compareTo(bSeverity);
          primary = typeCmp != 0 ? typeCmp : a.logCreationDate.compareTo(b.logCreationDate);
      }

      return query.sortDirection == SortDirection.asc ? primary : -primary;
    });

    return sorted;
  }
}
