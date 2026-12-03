// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anomaly.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnomalyCWProxy {
  Anomaly id(String id);

  Anomaly caseId(String? caseId);

  Anomaly evidence(AnomalyEvidence? evidence);

  Anomaly kind(AnomalyKind kind);

  Anomaly rule(String rule);

  Anomaly score(num score);

  Anomaly summary(String summary);

  Anomaly details(Map<String, Object?> details);

  Anomaly limitations(String limitations);

  Anomaly engine(String engine);

  Anomaly modelVersion(String modelVersion);

  Anomaly jobId(String? jobId);

  Anomaly status(AnomalyStatus status);

  Anomaly reviewNote(String? reviewNote);

  Anomaly reviewedBy(String? reviewedBy);

  Anomaly reviewedAt(DateTime? reviewedAt);

  Anomaly createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Anomaly(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Anomaly(...).copyWith(id: 12, name: "My name")
  /// ````
  Anomaly call({
    String id,
    String? caseId,
    AnomalyEvidence? evidence,
    AnomalyKind kind,
    String rule,
    num score,
    String summary,
    Map<String, Object?> details,
    String limitations,
    String engine,
    String modelVersion,
    String? jobId,
    AnomalyStatus status,
    String? reviewNote,
    String? reviewedBy,
    DateTime? reviewedAt,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnomaly.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnomaly.copyWith.fieldName(...)`
class _$AnomalyCWProxyImpl implements _$AnomalyCWProxy {
  const _$AnomalyCWProxyImpl(this._value);

  final Anomaly _value;

  @override
  Anomaly id(String id) => this(id: id);

  @override
  Anomaly caseId(String? caseId) => this(caseId: caseId);

  @override
  Anomaly evidence(AnomalyEvidence? evidence) => this(evidence: evidence);

  @override
  Anomaly kind(AnomalyKind kind) => this(kind: kind);

  @override
  Anomaly rule(String rule) => this(rule: rule);

  @override
  Anomaly score(num score) => this(score: score);

  @override
  Anomaly summary(String summary) => this(summary: summary);

  @override
  Anomaly details(Map<String, Object?> details) => this(details: details);

  @override
  Anomaly limitations(String limitations) => this(limitations: limitations);

  @override
  Anomaly engine(String engine) => this(engine: engine);

  @override
  Anomaly modelVersion(String modelVersion) => this(modelVersion: modelVersion);

  @override
  Anomaly jobId(String? jobId) => this(jobId: jobId);

  @override
  Anomaly status(AnomalyStatus status) => this(status: status);

  @override
  Anomaly reviewNote(String? reviewNote) => this(reviewNote: reviewNote);

  @override
  Anomaly reviewedBy(String? reviewedBy) => this(reviewedBy: reviewedBy);

  @override
  Anomaly reviewedAt(DateTime? reviewedAt) => this(reviewedAt: reviewedAt);

  @override
  Anomaly createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Anomaly(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Anomaly(...).copyWith(id: 12, name: "My name")
  /// ````
  Anomaly call({
    Object? id = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? evidence = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? rule = const $CopyWithPlaceholder(),
    Object? score = const $CopyWithPlaceholder(),
    Object? summary = const $CopyWithPlaceholder(),
    Object? details = const $CopyWithPlaceholder(),
    Object? limitations = const $CopyWithPlaceholder(),
    Object? engine = const $CopyWithPlaceholder(),
    Object? modelVersion = const $CopyWithPlaceholder(),
    Object? jobId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? reviewNote = const $CopyWithPlaceholder(),
    Object? reviewedBy = const $CopyWithPlaceholder(),
    Object? reviewedAt = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return Anomaly(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String?,
      evidence: evidence == const $CopyWithPlaceholder()
          ? _value.evidence
          // ignore: cast_nullable_to_non_nullable
          : evidence as AnomalyEvidence?,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as AnomalyKind,
      rule: rule == const $CopyWithPlaceholder()
          ? _value.rule
          // ignore: cast_nullable_to_non_nullable
          : rule as String,
      score: score == const $CopyWithPlaceholder()
          ? _value.score
          // ignore: cast_nullable_to_non_nullable
          : score as num,
      summary: summary == const $CopyWithPlaceholder()
          ? _value.summary
          // ignore: cast_nullable_to_non_nullable
          : summary as String,
      details: details == const $CopyWithPlaceholder()
          ? _value.details
          // ignore: cast_nullable_to_non_nullable
          : details as Map<String, Object?>,
      limitations: limitations == const $CopyWithPlaceholder()
          ? _value.limitations
          // ignore: cast_nullable_to_non_nullable
          : limitations as String,
      engine: engine == const $CopyWithPlaceholder()
          ? _value.engine
          // ignore: cast_nullable_to_non_nullable
          : engine as String,
      modelVersion: modelVersion == const $CopyWithPlaceholder()
          ? _value.modelVersion
          // ignore: cast_nullable_to_non_nullable
          : modelVersion as String,
      jobId: jobId == const $CopyWithPlaceholder()
          ? _value.jobId
          // ignore: cast_nullable_to_non_nullable
          : jobId as String?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AnomalyStatus,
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

extension $AnomalyCopyWith on Anomaly {
  /// Returns a callable class that can be used as follows: `instanceOfAnomaly.copyWith(...)` or like so:`instanceOfAnomaly.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnomalyCWProxy get copyWith => _$AnomalyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Anomaly _$AnomalyFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Anomaly', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'caseId',
      'evidence',
      'kind',
      'rule',
      'score',
      'summary',
      'details',
      'limitations',
      'engine',
      'modelVersion',
      'jobId',
      'status',
      'reviewNote',
      'reviewedBy',
      'reviewedAt',
      'createdAt',
    ],
  );
  final val = Anomaly(
    id: $checkedConvert('id', (v) => v as String),
    caseId: $checkedConvert('caseId', (v) => v as String?),
    evidence: $checkedConvert(
      'evidence',
      (v) => v == null
          ? null
          : AnomalyEvidence.fromJson(v as Map<String, dynamic>),
    ),
    kind: $checkedConvert('kind', (v) => $enumDecode(_$AnomalyKindEnumMap, v)),
    rule: $checkedConvert('rule', (v) => v as String),
    score: $checkedConvert('score', (v) => v as num),
    summary: $checkedConvert('summary', (v) => v as String),
    details: $checkedConvert('details', (v) => v as Map<String, dynamic>),
    limitations: $checkedConvert('limitations', (v) => v as String),
    engine: $checkedConvert('engine', (v) => v as String),
    modelVersion: $checkedConvert('modelVersion', (v) => v as String),
    jobId: $checkedConvert('jobId', (v) => v as String?),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$AnomalyStatusEnumMap, v),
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

Map<String, dynamic> _$AnomalyToJson(Anomaly instance) => <String, dynamic>{
  'id': instance.id,
  'caseId': instance.caseId,
  'evidence': instance.evidence?.toJson(),
  'kind': _$AnomalyKindEnumMap[instance.kind]!,
  'rule': instance.rule,
  'score': instance.score,
  'summary': instance.summary,
  'details': instance.details,
  'limitations': instance.limitations,
  'engine': instance.engine,
  'modelVersion': instance.modelVersion,
  'jobId': instance.jobId,
  'status': _$AnomalyStatusEnumMap[instance.status]!,
  'reviewNote': instance.reviewNote,
  'reviewedBy': instance.reviewedBy,
  'reviewedAt': instance.reviewedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$AnomalyKindEnumMap = {
  AnomalyKind.ELA_SUSPECT: 'ELA_SUSPECT',
  AnomalyKind.METADATA_INCONSISTENT: 'METADATA_INCONSISTENT',
  AnomalyKind.DEEPFAKE_SUSPECT: 'DEEPFAKE_SUSPECT',
  AnomalyKind.FORMAT_CHANGE: 'FORMAT_CHANGE',
  AnomalyKind.LOCATION_TIME_CONFLICT: 'LOCATION_TIME_CONFLICT',
  AnomalyKind.INSIDER_ACCESS: 'INSIDER_ACCESS',
};

const _$AnomalyStatusEnumMap = {
  AnomalyStatus.OPEN: 'OPEN',
  AnomalyStatus.DISMISSED: 'DISMISSED',
  AnomalyStatus.ESCALATED: 'ESCALATED',
  AnomalyStatus.CONFIRMED: 'CONFIRMED',
};
