import 'package:json_annotation/json_annotation.dart';
import 'package:log_custom_printer/src/config_log.dart';
import 'package:log_custom_printer/src/extensions/date_time_log_helper.dart';
import 'package:log_custom_printer/src/log_printer_service.dart';
import 'package:log_custom_printer/src/utils/logger_ansi_color.dart';
import 'package:meta/meta.dart';

part 'logger_object.g.dart';

/// Base marker for log objects.
///
/// {@category Core}
sealed class LoggerObject {
  const new();
}

/// Base contract for log objects that can be printed and serialized.
///
/// @{param message} is the log message.
/// @{param createdAt} is the creation time of the log.
/// @{param typeClass} is the class that emitted the log.
/// @{param tag} is the tag attached to the log.
/// {@category Core}
@JsonSerializable()
class LoggerObjectBase(
  /// Main log message.
  @JsonKey(name: 'message') final String message, {
  DateTime? createdAt,
  Type? typeClass,
  this.tag,
}) extends LoggerObject {
  this
    : assert(
        message.isNotEmpty && message.trim().isNotEmpty,
        'Message cannot be empty or whitespace only',
      ) {
    className = typeClass?.toString() ?? runtimeType.toString();
    logCreationDate = createdAt ?? DateTime.now();
  }

  factory fromJson(Map<String, dynamic> json) => _$LoggerObjectBaseFromJson(json);

  /// Class/source that emitted the log.
  late String className;

  /// Tags attached to the log.
  /// This is the tag that will be used to search for the log.
  /// If it is not provided, the tag will be null.
  @JsonKey(name: 'tagLog')
  final String? tag;

  /// Creation time of this log.
  @JsonKey(name: 'logCreationDate')
  DateTime logCreationDate = createdAt ?? DateTime.now();

  int? _idLog;

  /// When `true`, this log is processed even if [ConfigLog.enableLog] is `false`.
  bool get alwaysPrint => false;

  @JsonKey(name: 'idLog')
  int get idLog {
    _idLog ??= DateTime.now().millisecondsSinceEpoch;
    return _idLog!;
  }

  /// Formatted log header (runtime type + source class).
  String get _logHeader =>
      runtimeType.toString().toUpperCase() +
      (className.isNotEmpty ? ' - $className'.toUpperCase() : '');

  /// ANSI color/style for this log type.
  @mustBeOverridden
  LoggerAnsiColor getColor() => const LoggerAnsiColor(enumAnsiColors: EnumAnsiColors.white);

  /// Returns formatted message with optional ANSI color.
  String getMessage({bool withColor = true}) {
    final messageFormated = '${logCreationDate.logFullDateTime} $message';
    final formattedLine = withColor ? getColor().call(messageFormated) : messageFormated;

    return formattedLine;
  }

  /// Returns formatted log header with optional ANSI color.
  String getStartLog({bool withColor = true}) {
    if (withColor) {
      return getColor().call(_logHeader);
    }
    return _logHeader;
  }

  /// Sends the log using the configured service from [getLogPrinterService].
  @mustCallSuper
  void sendLog() {
    final logPrinterService = getLogPrinterService();

    logPrinterService.executePrint(this);
  }

  /// Serializes the log object into JSON.
  Map<String, dynamic> toJson() => _$LoggerObjectBaseToJson(this);
  @override
  String toString() {
    return '${getStartLog()} - ${getMessage()}';
  }
}
