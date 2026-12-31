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
      final val = GroupType(name: $checkedConvert('name', (v) => v as String));
      return val;
    });

Map<String, dynamic> _$GroupTypeToJson(GroupType instance) => <String, dynamic>{
  'name': instance.name,
};
