// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copyright_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopyrightDef _$CopyrightDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['text', 'type']);
  return CopyrightDef(
    copyrightDetails: json['text'] as String,
    copyrightType: $enumDecode(_$CopyRightTypeEnumMap, json['type']),
  );
}

Map<String, dynamic> _$CopyrightDefToJson(CopyrightDef instance) =>
    <String, dynamic>{
      'text': instance.copyrightDetails,
      'type': _$CopyRightTypeEnumMap[instance.copyrightType]!,
    };

const _$CopyrightDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'text': {'type': 'string'},
    'type': {
      'enum': ['C', 'P'],
    },
  },
  'required': ['text', 'type'],
};

const _$CopyRightTypeEnumMap = {
  CopyRightType.CopyRight: 'C',
  CopyRightType.Performance: 'P',
};
