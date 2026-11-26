import 'package:any_date/any_date.dart';
import 'package:idk_some_flutter_app/data/album/album_tracks_def.dart';
import 'package:idk_some_flutter_app/data/album/album_type.dart';
import 'package:idk_some_flutter_app/data/artist/artist_lite_def.dart';
import 'package:idk_some_flutter_app/data/common/copyright_def.dart';
import 'package:idk_some_flutter_app/data/common/image_def.dart';
import 'package:idk_some_flutter_app/data/common/restrictions_def.dart';
import 'package:json_annotation/json_annotation.dart';

part 'album_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class AlbumDef {
  @JsonKey(name: "id", required: true)
  final String id;

  // Album Details
  @JsonKey(name: "name", required: true)
  final String name;
  @JsonKey(name: "album_type", required: true)
  final AlbumType albumType;
  @JsonKey(name: "images", required: true)
  final List<ImageDef> images;
  @JsonKey(name: "total_tracks", required: true)
  final int trackCount;
  @JsonKey(
    name: "release_date",
    required: true,
    fromJson: _releaseDateStringToDateTime,
    toJson: _releaseDateDateTimeToString,
  )
  final DateTime releaseDate;
  @JsonKey(name: "artists", required: true)
  final List<ArtistLiteDef> artists;

  @JsonKey(name: "restrictions")
  RestrictionsDef? restrictions;
  @JsonKey(name: "uri", defaultValue: "")
  String uri = "";

  // Tracks
  @JsonKey(name: "tracks", required: true)
  final AlbumTracksDef tracks;

  // Copyright
  @JsonKey(name: "copyrights", defaultValue: [])
  List<CopyrightDef> copyrights = [];

  // External Music IDs
  @JsonKey(name: "isrc", readValue: _readExternalId, defaultValue: "")
  String isrc = "";
  @JsonKey(name: "ean", readValue: _readExternalId, defaultValue: "")
  String ean = "";
  @JsonKey(name: "upc", readValue: _readExternalId, defaultValue: "")
  String upc = "";

  // Additional Details
  @JsonKey(name: "href", defaultValue: "")
  String detailsUrl = "";
  @JsonKey(name: "external_urls", defaultValue: {})
  Map<String, String> externalUrls = {};

  AlbumDef({
    required this.id,
    required this.albumType,
    required this.name,
    required this.images,
    required this.trackCount,
    required this.releaseDate,
    required this.artists,
    required this.tracks,
  });

  factory AlbumDef.fromJson(Map<String, dynamic> json) => _$AlbumDefFromJson(json);

  Map<String, dynamic> toJson() => _$AlbumDefToJson(this);

  static const Map<String, Object> jsonSchema = _$AlbumDefJsonSchema;

  static Object? _readExternalId(Map json, String key) {
    final externalIds = json['external_ids'];

    return externalIds is Map ? externalIds[key] : null;
  }

  // Custom Json Parsers
  static DateTime _releaseDateStringToDateTime(String releaseDateString) {
    final AnyDate parser = AnyDate();
    return parser.parse(releaseDateString);
  }

  static String _releaseDateDateTimeToString(DateTime dateTime) {
    return dateTime.toIso8601String();
  }
}
