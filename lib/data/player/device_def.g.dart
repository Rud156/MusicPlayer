// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceDef _$DeviceDefFromJson(Map<String, dynamic> json) =>
    DeviceDef(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        type:
            $enumDecodeNullable(_$DeviceTypeEnumMap, json['type'], unknownValue: DeviceType.Unknown) ??
            DeviceType.Computer,
        isActive: json['is_active'] as bool? ?? true,
        supportsVolume: json['supports_volume'] as bool? ?? true,
      )
      ..volumePercent = (json['volume_percent'] as num?)?.toInt() ?? 100
      ..isPrivateSession = json['is_private_session'] as bool? ?? false
      ..isRestricted = json['is_restricted'] as bool? ?? false;

Map<String, dynamic> _$DeviceDefToJson(DeviceDef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': _$DeviceTypeEnumMap[instance.type]!,
  'is_active': instance.isActive,
  'supports_volume': instance.supportsVolume,
  'volume_percent': instance.volumePercent,
  'is_private_session': instance.isPrivateSession,
  'is_restricted': instance.isRestricted,
};

const _$DeviceDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'id': {'type': 'string', 'default': ''},
    'name': {'type': 'string', 'default': ''},
    'type': {
      'enum': [
        'Computer',
        'Smartphone',
        'Speaker',
        'TV',
        'AudioDongle',
        'GameConsole',
        'Automobile',
        'Tablet',
        'CastAudio',
        'Unknown',
      ],
      'default': 'Computer',
    },
    'is_active': {'type': 'boolean', 'default': true},
    'supports_volume': {'type': 'boolean', 'default': true},
    'volume_percent': {'type': 'integer', 'default': 100},
    'is_private_session': {'type': 'boolean', 'default': false},
    'is_restricted': {'type': 'boolean', 'default': false},
  },
};

const _$DeviceTypeEnumMap = {
  DeviceType.Computer: 'Computer',
  DeviceType.Smartphone: 'Smartphone',
  DeviceType.Speaker: 'Speaker',
  DeviceType.TV: 'TV',
  DeviceType.AudioDongle: 'AudioDongle',
  DeviceType.GameConsole: 'GameConsole',
  DeviceType.Automobile: 'Automobile',
  DeviceType.Tablet: 'Tablet',
  DeviceType.CastAudio: 'CastAudio',
  DeviceType.Unknown: 'Unknown',
};
