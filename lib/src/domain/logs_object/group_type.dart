import 'package:json_annotation/json_annotation.dart';
import 'package:log_custom_printer/src/domain/log_helpers/enum_logger_type.dart';
import 'package:log_custom_printer/src/domain/log_helpers/logger_enum.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_json_list_type.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_object.dart';

part 'group_type.g.dart';

@JsonSerializable()
final class GroupType {
  new({
    required this.name,
    this.maxLogEntries = 100,
    Map<EnumLoggerType, LoggerJsonListType>? mapLogs,
  }) : mapLogs =
           mapLogs?.map((type, logs) => MapEntry(type, logs.withCapacity(maxLogEntries))) ?? {} {
    if (maxLogEntries < 1) {
      throw ArgumentError.value(maxLogEntries, 'maxLogEntries', 'Must be positive');
    }
  }
  factory fromJson(Map<String, dynamic> json) => _$GroupTypeFromJson(json);

  final Map<EnumLoggerType, LoggerJsonListType> mapLogs;
  final String name;
  final int maxLogEntries;

  void addLog(LoggerObjectBase log) {
    final logs = mapLogs[log.enumLoggerType] ??= LoggerJsonListType(
      type: log.enumLoggerType,
      valueMaxNumberOfEntries: maxLogEntries,
    );
    logs.addLogger(log);
  }

  /// Sorts the group by log creation date, newest first.
  void applySort() {
    for (final loggerJsonListType in mapLogs.values) {
      loggerJsonListType.applySort();
    }
  }

  Map<String, dynamic> toJson() => _$GroupTypeToJson(this);
}
