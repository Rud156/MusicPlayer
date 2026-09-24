// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ImageDef _$ImageDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['url', 'width', 'height']);
  return ImageDef(
    url: json['url'] as String,
    width: (json['width'] as num).toInt(),
    height: (json['height'] as num).toInt(),
  );
}

Map<String, dynamic> _$ImageDefToJson(ImageDef instance) => <String, dynamic>{
  'url': instance.url,
  'width': instance.width,
  'height': instance.height,
};

const _$ImageDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'url': {'type': 'string'},
    'width': {'type': 'integer'},
    'height': {'type': 'integer'},
  },
  'required': ['url', 'width', 'height'],
};
