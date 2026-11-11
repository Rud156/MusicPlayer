import 'package:idk_some_flutter_app/services/rpc_service.dart';
import 'package:json_annotation/json_annotation.dart';

part 'spotify_error_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class SpotifyErrorDef {
  @JsonKey(name: "error", required: true)
  final SpotifyErrorDetailsDef error;

  RpcData? rpcData;

  SpotifyErrorDef({required this.error, this.rpcData});

  factory SpotifyErrorDef.fromJson(Map<String, dynamic> json) => _$SpotifyErrorDefFromJson(json);

  Map<String, dynamic> toJson() => _$SpotifyErrorDefToJson(this);

  static const Map<String, Object> jsonSchema = _$SpotifyErrorDefJsonSchema;
}

@JsonSerializable(createJsonSchema: true)
class SpotifyErrorDetailsDef {
  @JsonKey(name: "status", required: true)
  final int status;

  @JsonKey(name: "message", required: true)
  final String message;

  SpotifyErrorDetailsDef({required this.status, required this.message});

  factory SpotifyErrorDetailsDef.fromJson(Map<String, dynamic> json) => _$SpotifyErrorDetailsDefFromJson(json);

  Map<String, dynamic> toJson() => _$SpotifyErrorDetailsDefToJson(this);

  static const Map<String, Object> jsonSchema = _$SpotifyErrorDetailsDefJsonSchema;
}
