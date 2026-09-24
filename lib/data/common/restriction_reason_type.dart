enum RestrictionReasonType {
  None("none"),
  Market("market"),
  Product("product"),
  Explicit("explicit");

  final String restrictedReason;

  const RestrictionReasonType(this.restrictedReason);

  factory RestrictionReasonType.fromSpotifyJson(Map<String, String>? json) {
    final String restrictedReason = json?["reason"] ?? "";
    return switch (restrictedReason) {
      "market" => RestrictionReasonType.Market,
      "product" => RestrictionReasonType.Product,
      "explicit" => RestrictionReasonType.Explicit,
      _ => RestrictionReasonType.None,
    };
  }
}
