import 'package:json_annotation/json_annotation.dart';

part 'device_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class DeviceDef {
  static const int MinVolume = 0;
  static const int MaxVolume = 100;

  @JsonKey(name: "id", defaultValue: "")
  final String id;
  @JsonKey(name: "name", defaultValue: "")
  final String name;
  @JsonKey(name: "type", defaultValue: DeviceType.Computer, unknownEnumValue: DeviceType.Unknown)
  final DeviceType type;
  @JsonKey(name: "is_active", defaultValue: true)
  final bool isActive;

  // Volume
  @JsonKey(name: "supports_volume", defaultValue: true)
  final bool supportsVolume;
  @JsonKey(name: "volume_percent", defaultValue: 100)
  int volumePercent = MaxVolume;

  // Additional Details
  @JsonKey(name: "is_private_session", defaultValue: false)
  bool isPrivateSession = false;
  @JsonKey(name: "is_restricted", defaultValue: false)
  bool isRestricted = false;

  DeviceDef({
    required this.id,
    required this.name,
    required this.type,
    required this.isActive,
    required this.supportsVolume,
  });

  factory DeviceDef.fromJson(Map<String, dynamic> json) => _$DeviceDefFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceDefToJson(this);

  static const Map<String, Object> jsonSchema = _$DeviceDefJsonSchema;
}

@JsonEnum(valueField: "type")
enum DeviceType {
  Computer("Computer"),
  Smartphone("Smartphone"),
  Speaker("Speaker"),
  TV("TV"),
  AudioDongle("AudioDongle"),
  GameConsole("GameConsole"),
  Automobile("Automobile"),
  Tablet("Tablet"),
  CastAudio("CastAudio"),
  Unknown("Unknown");

  final String type;

  const DeviceType(this.type);
}
