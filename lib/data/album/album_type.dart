import 'package:json_annotation/json_annotation.dart';

@JsonEnum(valueField: "albumType")
enum AlbumType {
  Album("album"),
  Single("single"),
  Compilation("compilation");

  final String albumType;

  const AlbumType(this.albumType);
}
