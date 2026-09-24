enum AlbumType {
  Album("album"),
  Single("single"),
  Compilation("compilation");

  final String albumType;

  const AlbumType(this.albumType);

  factory AlbumType.fromSpotifyJson(String json) {
    return switch (json) {
      "album" => AlbumType.Album,
      "single" => AlbumType.Single,
      "compilation" => AlbumType.Compilation,
      _ => throw FormatException("Invalid JSON format for AlbumType"),
    };
  }
}
