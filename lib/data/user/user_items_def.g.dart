// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_items_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserItemsDef<T> _$UserItemsDefFromJson<T>(Map<String, dynamic> json, T Function(Object? json) fromJsonT) {
  $checkKeys(json, requiredKeys: const ['href', 'items']);
  return UserItemsDef<T>(
      additionalItemDetailsUrl: json['href'] as String,
      items: (json['items'] as List<dynamic>).map(fromJsonT).toList(),
    )
    ..nextPageAdditionalItemDetailsUrl = json['next'] as String? ?? ''
    ..previousPageAdditionalItemDetailsUrl = json['previous'] as String? ?? '';
}

Map<String, dynamic> _$UserItemsDefToJson<T>(UserItemsDef<T> instance, Object? Function(T value) toJsonT) =>
    <String, dynamic>{
      'href': instance.additionalItemDetailsUrl,
      'next': instance.nextPageAdditionalItemDetailsUrl,
      'previous': instance.previousPageAdditionalItemDetailsUrl,
      'items': instance.items.map(toJsonT).toList(),
    };
