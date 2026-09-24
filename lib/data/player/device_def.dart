class DeviceDef {
  final String id;
  final String name;
  final String type;
  final bool isActive;

  // Volume
  final bool supportsVolume;
  int volumePercent = 100;

  // Additional Details
  bool isPrivateSession = false;
  bool isRestricted = false;

  DeviceDef({
    required this.id,
    required this.name,
    required this.type,
    required this.isActive,
    required this.supportsVolume,
  });

  factory DeviceDef.fromSpotifyJson(Map<String, Object> json) {
    if (json case {
      "id": final String? jId,
      "is_active": final bool jIsActive,
      "is_private_session": final bool jIsPrivateSession,
      "is_restricted": final bool jIsRestricted,
      "name": final String jName,
      "type": final String jType,
      "volume_percent": final int jVolumePercent,
      "supports_volume": final bool jSupportsVolume,
    }) {
      final DeviceDef deviceDef = DeviceDef(
        id: jId ?? jName,
        isActive: jIsActive,
        name: jName,
        type: jType,
        supportsVolume: jSupportsVolume,
      );

      deviceDef.volumePercent = jVolumePercent;
      deviceDef.isPrivateSession = jIsPrivateSession;
      deviceDef.isRestricted = jIsRestricted;

      return deviceDef;
    } else {
      throw FormatException("Invalid JSON format for DeviceDef");
    }
  }
}
