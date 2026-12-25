import 'package:json_annotation/json_annotation.dart';

part 'restrictions_def.g.dart';

@JsonSerializable(createJsonSchema: true)
class RestrictionsDef {
  @JsonKey(name: "reason", defaultValue: RestrictionReasonType.None, required: true)
  final RestrictionReasonType reason;

  RestrictionsDef({required this.reason});

  factory RestrictionsDef.fromJson(Map<String, dynamic> json) => _$RestrictionsDefFromJson(json);

  Map<String, dynamic> toJson() => _$RestrictionsDefToJson(this);

  static const Map<String, Object> jsonSchema = _$RestrictionsDefJsonSchema;
}

@JsonEnum(valueField: "restrictedReason")
enum RestrictionReasonType {
  None("none"),
  Market("market"),
  Product("product"),
  Explicit("explicit"),
  AgeVerificationRequired("age_verification_required"),
  PaymentRequired("payment_required");

  final String restrictedReason;

  const RestrictionReasonType(this.restrictedReason);
}
