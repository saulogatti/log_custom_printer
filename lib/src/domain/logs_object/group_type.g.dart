// GENERATED CODE - DO NOT MODIFY BY HAND

// dart format width=100
// coverage:ignore-file
// ignore_for_file: document_ignores, unnecessary_null_checks, specify_nonobvious_property_types, cast_nullable_to_non_nullable

part of 'group_type.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GroupType _$GroupTypeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GroupType', json, ($checkedConvert) {
      final val = GroupType(
        name: $checkedConvert('name', (v) => v as String),
        maxLogEntries: $checkedConvert('maxLogEntries', (v) => (v as num?)?.toInt() ?? 100),
        mapLogs: $checkedConvert(
          'mapLogs',
          (v) => (v as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              $enumDecode(_$EnumLoggerTypeEnumMap, k),
              LoggerJsonListType.fromJson(e as Map<String, dynamic>),
            ),
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$GroupTypeToJson(GroupType instance) => <String, dynamic>{
  'mapLogs': instance.mapLogs.map((k, e) => MapEntry(_$EnumLoggerTypeEnumMap[k]!, e.toJson())),
  'name': instance.name,
  'maxLogEntries': instance.maxLogEntries,
};

const _$EnumLoggerTypeEnumMap = {
  EnumLoggerType.error: 'error',
  EnumLoggerType.debug: 'debug',
  EnumLoggerType.warning: 'warning',
  EnumLoggerType.info: 'info',
};
