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
}
