import 'package:json_annotation/json_annotation.dart';

part 'user_items_def.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class UserItemsDef<T> {
  @JsonKey(name: "href", required: true)
  final String additionalItemDetailsUrl;

  @JsonKey(name: "next", defaultValue: "")
  String nextPageAdditionalItemDetailsUrl = "";

  @JsonKey(name: "previous", defaultValue: "")
  String previousPageAdditionalItemDetailsUrl = "";

  @JsonKey(name: "items", required: true)
  final List<T> items;

  UserItemsDef({required this.additionalItemDetailsUrl, required this.items});

  factory UserItemsDef.fromJson(Map<String, dynamic> json, T Function(Object? json) fromJsonT) =>
      _$UserItemsDefFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$UserItemsDefToJson(this, toJsonT);
}
