// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restrictions_def.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RestrictionsDef _$RestrictionsDefFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['reason']);
  return RestrictionsDef(
    reason: $enumDecodeNullable(_$RestrictionReasonTypeEnumMap, json['reason']) ?? RestrictionReasonType.None,
  );
}

Map<String, dynamic> _$RestrictionsDefToJson(RestrictionsDef instance) => <String, dynamic>{
  'reason': _$RestrictionReasonTypeEnumMap[instance.reason]!,
};

const _$RestrictionsDefJsonSchema = {
  r'$schema': 'https://json-schema.org/draft/2020-12/schema',
  'type': 'object',
  'properties': {
    'reason': {
      'enum': ['none', 'market', 'product', 'explicit', 'age_verification_required', 'payment_required'],
      'default': 'none',
    },
  },
  'required': ['reason'],
};

const _$RestrictionReasonTypeEnumMap = {
  RestrictionReasonType.None: 'none',
  RestrictionReasonType.Market: 'market',
  RestrictionReasonType.Product: 'product',
  RestrictionReasonType.Explicit: 'explicit',
  RestrictionReasonType.AgeVerificationRequired: 'age_verification_required',
  RestrictionReasonType.PaymentRequired: 'payment_required',
};
