import 'package:json_annotation/json_annotation.dart';
import 'package:log_custom_printer/src/domain/log_helpers/enum_logger_type.dart';
import 'package:log_custom_printer/src/domain/log_helpers/logger_enum.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_json_list_type.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_object.dart';

part 'group_type.g.dart';

@JsonSerializable()
final class GroupType {
  new({required this.name, Map<EnumLoggerType, LoggerJsonListType>? mapLogs})
    : mapLogs = mapLogs ?? {};
  factory fromJson(Map<String, dynamic> json) => _$GroupTypeFromJson(json);

  final Map<EnumLoggerType, LoggerJsonListType> mapLogs;
  final String name;

  void addLog(LoggerObjectBase log, [int maxLogEntries = 100]) {
    mapLogs[log.enumLoggerType] ??= LoggerJsonListType(
      type: log.enumLoggerType,
      valueMaxNumberOfEntries: maxLogEntries,
    );
    mapLogs[log.enumLoggerType]?.addLogger(log);
  }

  /// Sorts the group by log creation date, newest first.
  void applySort() {
    for (final loggerJsonListType in mapLogs.values) {
      loggerJsonListType.applySort();
    }
  }

  Map<String, dynamic> toJson() => _$GroupTypeToJson(this);
}
