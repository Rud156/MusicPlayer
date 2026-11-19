import 'package:json_annotation/json_annotation.dart';

@JsonEnum(valueField: "albumType")
enum AlbumType {
  Album("album"),
  Single("single"),
  Compilation("compilation");

  final String albumType;

  const AlbumType(this.albumType);
}

extension AlbumTypeExtension on AlbumType {
  String get displayName {
    switch (this) {
      case AlbumType.Album:
        return "Album";
      case AlbumType.Single:
        return "Single";
      case AlbumType.Compilation:
        return "Compilation";
    }
  }

  String get simpleName {
    switch (this) {
      case AlbumType.Album:
        return "A";
      case AlbumType.Single:
        return "S";
      case AlbumType.Compilation:
        return "C";
    }
  }
}
