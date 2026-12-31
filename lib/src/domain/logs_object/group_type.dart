import 'package:json_annotation/json_annotation.dart';
import 'package:log_custom_printer/log_custom_printer.dart';
import 'package:log_custom_printer/src/domain/logs_object/logger_json_list_type.dart';

part 'group_type.g.dart';

@JsonSerializable()
final class GroupType {
  new({required this.name});
  factory fromJson(Map<String, dynamic> json) => _$GroupTypeFromJson(json);

  final String name;
  final Map<EnumLoggerType, LoggerJsonListType> logs = {};

  void addLog(LoggerObjectBase log) {
    logs[log.enumLoggerType] ??= LoggerJsonListType(type: log.enumLoggerType);
    logs[log.enumLoggerType]?.addLogger(log);
  }

  void removeLog(LoggerObjectBase log) {
    logs[log.enumLoggerType]?.removeById(log.idLog);
  }

  Map<String, dynamic> toJson() => _$GroupTypeToJson(this);
}
