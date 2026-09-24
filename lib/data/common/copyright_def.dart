class CopyrightDef {
  final String copyrightDetails;
  final CopyRightType copyrightType;

  CopyrightDef({required this.copyrightDetails, required this.copyrightType});

  factory CopyrightDef.fromSpotifyJson(Map<String, String> json) {
    if (json case ({"text": final String copyrightDetails, "type": final String copyrightType})) {
      return CopyrightDef(
        copyrightDetails: copyrightDetails,
        copyrightType: CopyRightType.fromSpotifyJson(copyrightType),
      );
    } else {
      throw ArgumentError("Invalid JSON format for CopyrightDef");
    }
  }
}

enum CopyRightType {
  CopyRight("C"),
  Performance("P");

  final String copyrightType;

  const CopyRightType(this.copyrightType);

  factory CopyRightType.fromSpotifyJson(String json) {
    return switch (json) {
      "C" => CopyRightType.CopyRight,
      "P" => CopyRightType.Performance,
      _ => throw ArgumentError("Unknown copyright type: $json"),
    };
  }
}
