import 'package:json_annotation/json_annotation.dart';
import 'package:log_custom_printer/log_custom_printer.dart' show ConfigLog;
import 'package:log_custom_printer/src/config_log.dart' show ConfigLog;
import 'package:log_custom_printer/src/domain/logs_object/logger_object.dart';
import 'package:log_custom_printer/src/utils/logger_ansi_color.dart';
import 'package:log_custom_printer/src/utils/stack_trace_extensions.dart';

part 'error_log.g.dart';

/// Error log with red formatting and stack trace support.
///
/// Always processed regardless of [ConfigLog.enableLog].
///
/// {@category Log Types}
@JsonSerializable()
class ErrorLog(
  super.message,

  /// Stack trace associated with the error.
  @StackTraceConverter() final StackTrace stackTrace, {
  super.createdAt,
  super.typeClass,
  @ObjectConverter() final Object? object,
  super.tag,
}) extends LoggerObjectBase {
  /// Creates an instance from JSON.
  factory fromJson(Map<String, dynamic> json) => _$ErrorLogFromJson(json);

  @override
  bool get alwaysPrint => true;

  @override
  LoggerAnsiColor getColor() {
    return const LoggerAnsiColor(enumAnsiColors: EnumAnsiColors.red);
  }

  @override
  String getMessage({bool withColor = true}) {
    final Map<String, dynamic> str = stackTrace.stackInMap(100);
    final LoggerAnsiColor color = getColor();
    final List<String> strMessage = super
        .getMessage(withColor: withColor)
        .split('\n')
        .map((e) => withColor ? color.call(e) : e)
        .toList();

    for (final MapEntry<String, dynamic> entry in str.entries) {
      if (withColor) {
        strMessage.add(color.call('${entry.key} = ${entry.value}'));
      } else {
        strMessage.add('${entry.key} = ${entry.value}');
      }
    }
    if (object != null) {
      strMessage.add(color.call('Object: $object'));
    }
    return strMessage.join('\n\t');
  }

  @override
  Map<String, dynamic> toJson() => _$ErrorLogToJson(this);
}

class ObjectConverter implements JsonConverter<Object?, String> {
  const new();

  @override
  Object? fromJson(Object? json) {
    return json;
  }

  @override
  String toJson(Object? object) {
    return object.toString();
  }
}

/// JSON converter for [StackTrace] values.
///
/// {@category Utilities}
class const StackTraceConverter() implements JsonConverter<StackTrace, String> {
  @override
  /// Rebuilds a [StackTrace] from [json] text.
  StackTrace fromJson(String json) {
    return StackTrace.fromString(json);
  }

  @override
  /// Serializes [object] to string JSON value.
  String toJson(StackTrace object) {
    return object.toString();
  }
}
