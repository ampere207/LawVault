// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correlation_suggestion.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CorrelationSuggestionCWProxy {
  CorrelationSuggestion id(String id);

  CorrelationSuggestion caseId(String caseId);

  CorrelationSuggestion a(CorrelationItem a);

  CorrelationSuggestion b(CorrelationItem b);

  CorrelationSuggestion relation(CorrelationRelation relation);

  CorrelationSuggestion confidence(num confidence);

  CorrelationSuggestion probs(Map<String, num> probs);

  CorrelationSuggestion uncertainty(num uncertainty);

  CorrelationSuggestion reasons(List<CorrelationReason> reasons);

  CorrelationSuggestion engine(String engine);

  CorrelationSuggestion modelVersion(String modelVersion);

  CorrelationSuggestion status(SuggestionStatus status);

  CorrelationSuggestion reviewLabel(CorrelationRelation? reviewLabel);

  CorrelationSuggestion reviewNote(String? reviewNote);

  CorrelationSuggestion reviewedBy(String? reviewedBy);

  CorrelationSuggestion reviewedAt(DateTime? reviewedAt);

  CorrelationSuggestion createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationSuggestion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationSuggestion(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationSuggestion call({
    String id,
    String caseId,
    CorrelationItem a,
    CorrelationItem b,
    CorrelationRelation relation,
    num confidence,
    Map<String, num> probs,
    num uncertainty,
    List<CorrelationReason> reasons,
    String engine,
    String modelVersion,
    SuggestionStatus status,
    CorrelationRelation? reviewLabel,
    String? reviewNote,
    String? reviewedBy,
    DateTime? reviewedAt,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCorrelationSuggestion.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCorrelationSuggestion.copyWith.fieldName(...)`
class _$CorrelationSuggestionCWProxyImpl
    implements _$CorrelationSuggestionCWProxy {
  const _$CorrelationSuggestionCWProxyImpl(this._value);

  final CorrelationSuggestion _value;

  @override
  CorrelationSuggestion id(String id) => this(id: id);

  @override
  CorrelationSuggestion caseId(String caseId) => this(caseId: caseId);

  @override
  CorrelationSuggestion a(CorrelationItem a) => this(a: a);

  @override
  CorrelationSuggestion b(CorrelationItem b) => this(b: b);

  @override
  CorrelationSuggestion relation(CorrelationRelation relation) =>
      this(relation: relation);

  @override
  CorrelationSuggestion confidence(num confidence) =>
      this(confidence: confidence);

  @override
  CorrelationSuggestion probs(Map<String, num> probs) => this(probs: probs);

  @override
  CorrelationSuggestion uncertainty(num uncertainty) =>
      this(uncertainty: uncertainty);

  @override
  CorrelationSuggestion reasons(List<CorrelationReason> reasons) =>
      this(reasons: reasons);

  @override
  CorrelationSuggestion engine(String engine) => this(engine: engine);

  @override
  CorrelationSuggestion modelVersion(String modelVersion) =>
      this(modelVersion: modelVersion);

  @override
  CorrelationSuggestion status(SuggestionStatus status) => this(status: status);

  @override
  CorrelationSuggestion reviewLabel(CorrelationRelation? reviewLabel) =>
      this(reviewLabel: reviewLabel);

  @override
  CorrelationSuggestion reviewNote(String? reviewNote) =>
      this(reviewNote: reviewNote);

  @override
  CorrelationSuggestion reviewedBy(String? reviewedBy) =>
      this(reviewedBy: reviewedBy);

  @override
  CorrelationSuggestion reviewedAt(DateTime? reviewedAt) =>
      this(reviewedAt: reviewedAt);

  @override
  CorrelationSuggestion createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationSuggestion(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationSuggestion(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationSuggestion call({
    Object? id = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? a = const $CopyWithPlaceholder(),
    Object? b = const $CopyWithPlaceholder(),
    Object? relation = const $CopyWithPlaceholder(),
    Object? confidence = const $CopyWithPlaceholder(),
    Object? probs = const $CopyWithPlaceholder(),
    Object? uncertainty = const $CopyWithPlaceholder(),
    Object? reasons = const $CopyWithPlaceholder(),
    Object? engine = const $CopyWithPlaceholder(),
    Object? modelVersion = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? reviewLabel = const $CopyWithPlaceholder(),
    Object? reviewNote = const $CopyWithPlaceholder(),
    Object? reviewedBy = const $CopyWithPlaceholder(),
    Object? reviewedAt = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return CorrelationSuggestion(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
      a: a == const $CopyWithPlaceholder()
          ? _value.a
          // ignore: cast_nullable_to_non_nullable
          : a as CorrelationItem,
      b: b == const $CopyWithPlaceholder()
          ? _value.b
          // ignore: cast_nullable_to_non_nullable
          : b as CorrelationItem,
      relation: relation == const $CopyWithPlaceholder()
          ? _value.relation
          // ignore: cast_nullable_to_non_nullable
          : relation as CorrelationRelation,
      confidence: confidence == const $CopyWithPlaceholder()
          ? _value.confidence
          // ignore: cast_nullable_to_non_nullable
          : confidence as num,
      probs: probs == const $CopyWithPlaceholder()
          ? _value.probs
          // ignore: cast_nullable_to_non_nullable
          : probs as Map<String, num>,
      uncertainty: uncertainty == const $CopyWithPlaceholder()
          ? _value.uncertainty
          // ignore: cast_nullable_to_non_nullable
          : uncertainty as num,
      reasons: reasons == const $CopyWithPlaceholder()
          ? _value.reasons
          // ignore: cast_nullable_to_non_nullable
          : reasons as List<CorrelationReason>,
      engine: engine == const $CopyWithPlaceholder()
          ? _value.engine
          // ignore: cast_nullable_to_non_nullable
          : engine as String,
      modelVersion: modelVersion == const $CopyWithPlaceholder()
          ? _value.modelVersion
          // ignore: cast_nullable_to_non_nullable
          : modelVersion as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as SuggestionStatus,
      reviewLabel: reviewLabel == const $CopyWithPlaceholder()
          ? _value.reviewLabel
          // ignore: cast_nullable_to_non_nullable
          : reviewLabel as CorrelationRelation?,
      reviewNote: reviewNote == const $CopyWithPlaceholder()
          ? _value.reviewNote
          // ignore: cast_nullable_to_non_nullable
          : reviewNote as String?,
      reviewedBy: reviewedBy == const $CopyWithPlaceholder()
          ? _value.reviewedBy
          // ignore: cast_nullable_to_non_nullable
          : reviewedBy as String?,
      reviewedAt: reviewedAt == const $CopyWithPlaceholder()
          ? _value.reviewedAt
          // ignore: cast_nullable_to_non_nullable
          : reviewedAt as DateTime?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $CorrelationSuggestionCopyWith on CorrelationSuggestion {
  /// Returns a callable class that can be used as follows: `instanceOfCorrelationSuggestion.copyWith(...)` or like so:`instanceOfCorrelationSuggestion.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CorrelationSuggestionCWProxy get copyWith =>
      _$CorrelationSuggestionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CorrelationSuggestion _$CorrelationSuggestionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CorrelationSuggestion', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'caseId',
      'a',
      'b',
      'relation',
      'confidence',
      'probs',
      'uncertainty',
      'reasons',
      'engine',
      'modelVersion',
      'status',
      'reviewLabel',
      'reviewNote',
      'reviewedBy',
      'reviewedAt',
      'createdAt',
    ],
  );
  final val = CorrelationSuggestion(
    id: $checkedConvert('id', (v) => v as String),
    caseId: $checkedConvert('caseId', (v) => v as String),
    a: $checkedConvert(
      'a',
      (v) => CorrelationItem.fromJson(v as Map<String, dynamic>),
    ),
    b: $checkedConvert(
      'b',
      (v) => CorrelationItem.fromJson(v as Map<String, dynamic>),
    ),
    relation: $checkedConvert(
      'relation',
      (v) => $enumDecode(_$CorrelationRelationEnumMap, v),
    ),
    confidence: $checkedConvert('confidence', (v) => v as num),
    probs: $checkedConvert('probs', (v) => Map<String, num>.from(v as Map)),
    uncertainty: $checkedConvert('uncertainty', (v) => v as num),
    reasons: $checkedConvert(
      'reasons',
      (v) => (v as List<dynamic>)
          .map((e) => CorrelationReason.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    engine: $checkedConvert('engine', (v) => v as String),
    modelVersion: $checkedConvert('modelVersion', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$SuggestionStatusEnumMap, v),
    ),
    reviewLabel: $checkedConvert(
      'reviewLabel',
      (v) => $enumDecodeNullable(_$CorrelationRelationEnumMap, v),
    ),
    reviewNote: $checkedConvert('reviewNote', (v) => v as String?),
    reviewedBy: $checkedConvert('reviewedBy', (v) => v as String?),
    reviewedAt: $checkedConvert(
      'reviewedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CorrelationSuggestionToJson(
  CorrelationSuggestion instance,
) => <String, dynamic>{
  'id': instance.id,
  'caseId': instance.caseId,
  'a': instance.a.toJson(),
  'b': instance.b.toJson(),
  'relation': _$CorrelationRelationEnumMap[instance.relation]!,
  'confidence': instance.confidence,
  'probs': instance.probs,
  'uncertainty': instance.uncertainty,
  'reasons': instance.reasons.map((e) => e.toJson()).toList(),
  'engine': instance.engine,
  'modelVersion': instance.modelVersion,
  'status': _$SuggestionStatusEnumMap[instance.status]!,
  'reviewLabel': _$CorrelationRelationEnumMap[instance.reviewLabel],
  'reviewNote': instance.reviewNote,
  'reviewedBy': instance.reviewedBy,
  'reviewedAt': instance.reviewedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$CorrelationRelationEnumMap = {
  CorrelationRelation.DUPLICATE: 'DUPLICATE',
  CorrelationRelation.RELATED: 'RELATED',
  CorrelationRelation.SUPPLEMENTARY: 'SUPPLEMENTARY',
  CorrelationRelation.UNRELATED: 'UNRELATED',
};

const _$SuggestionStatusEnumMap = {
  SuggestionStatus.SUGGESTED: 'SUGGESTED',
  SuggestionStatus.CONFIRMED: 'CONFIRMED',
  SuggestionStatus.REJECTED: 'REJECTED',
  SuggestionStatus.INCONCLUSIVE: 'INCONCLUSIVE',
};
