// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_analysis.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EvidenceAnalysisCWProxy {
  EvidenceAnalysis evidenceId(String evidenceId);

  EvidenceAnalysis originalSha256(String originalSha256);

  EvidenceAnalysis jobs(List<AnalysisJob> jobs);

  EvidenceAnalysis runs(List<AnalysisRun> runs);

  EvidenceAnalysis extracted(List<ExtractedContent> extracted);

  EvidenceAnalysis derivatives(List<Derivative> derivatives);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceAnalysis(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceAnalysis(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceAnalysis call({
    String evidenceId,
    String originalSha256,
    List<AnalysisJob> jobs,
    List<AnalysisRun> runs,
    List<ExtractedContent> extracted,
    List<Derivative> derivatives,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEvidenceAnalysis.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEvidenceAnalysis.copyWith.fieldName(...)`
class _$EvidenceAnalysisCWProxyImpl implements _$EvidenceAnalysisCWProxy {
  const _$EvidenceAnalysisCWProxyImpl(this._value);

  final EvidenceAnalysis _value;

  @override
  EvidenceAnalysis evidenceId(String evidenceId) =>
      this(evidenceId: evidenceId);

  @override
  EvidenceAnalysis originalSha256(String originalSha256) =>
      this(originalSha256: originalSha256);

  @override
  EvidenceAnalysis jobs(List<AnalysisJob> jobs) => this(jobs: jobs);

  @override
  EvidenceAnalysis runs(List<AnalysisRun> runs) => this(runs: runs);

  @override
  EvidenceAnalysis extracted(List<ExtractedContent> extracted) =>
      this(extracted: extracted);

  @override
  EvidenceAnalysis derivatives(List<Derivative> derivatives) =>
      this(derivatives: derivatives);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceAnalysis(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceAnalysis(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceAnalysis call({
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? originalSha256 = const $CopyWithPlaceholder(),
    Object? jobs = const $CopyWithPlaceholder(),
    Object? runs = const $CopyWithPlaceholder(),
    Object? extracted = const $CopyWithPlaceholder(),
    Object? derivatives = const $CopyWithPlaceholder(),
  }) {
    return EvidenceAnalysis(
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      originalSha256: originalSha256 == const $CopyWithPlaceholder()
          ? _value.originalSha256
          // ignore: cast_nullable_to_non_nullable
          : originalSha256 as String,
      jobs: jobs == const $CopyWithPlaceholder()
          ? _value.jobs
          // ignore: cast_nullable_to_non_nullable
          : jobs as List<AnalysisJob>,
      runs: runs == const $CopyWithPlaceholder()
          ? _value.runs
          // ignore: cast_nullable_to_non_nullable
          : runs as List<AnalysisRun>,
      extracted: extracted == const $CopyWithPlaceholder()
          ? _value.extracted
          // ignore: cast_nullable_to_non_nullable
          : extracted as List<ExtractedContent>,
      derivatives: derivatives == const $CopyWithPlaceholder()
          ? _value.derivatives
          // ignore: cast_nullable_to_non_nullable
          : derivatives as List<Derivative>,
    );
  }
}

extension $EvidenceAnalysisCopyWith on EvidenceAnalysis {
  /// Returns a callable class that can be used as follows: `instanceOfEvidenceAnalysis.copyWith(...)` or like so:`instanceOfEvidenceAnalysis.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EvidenceAnalysisCWProxy get copyWith => _$EvidenceAnalysisCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EvidenceAnalysis _$EvidenceAnalysisFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EvidenceAnalysis', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'evidenceId',
          'originalSha256',
          'jobs',
          'runs',
          'extracted',
          'derivatives',
        ],
      );
      final val = EvidenceAnalysis(
        evidenceId: $checkedConvert('evidenceId', (v) => v as String),
        originalSha256: $checkedConvert('originalSha256', (v) => v as String),
        jobs: $checkedConvert(
          'jobs',
          (v) => (v as List<dynamic>)
              .map((e) => AnalysisJob.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        runs: $checkedConvert(
          'runs',
          (v) => (v as List<dynamic>)
              .map((e) => AnalysisRun.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        extracted: $checkedConvert(
          'extracted',
          (v) => (v as List<dynamic>)
              .map((e) => ExtractedContent.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        derivatives: $checkedConvert(
          'derivatives',
          (v) => (v as List<dynamic>)
              .map((e) => Derivative.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$EvidenceAnalysisToJson(EvidenceAnalysis instance) =>
    <String, dynamic>{
      'evidenceId': instance.evidenceId,
      'originalSha256': instance.originalSha256,
      'jobs': instance.jobs.map((e) => e.toJson()).toList(),
      'runs': instance.runs.map((e) => e.toJson()).toList(),
      'extracted': instance.extracted.map((e) => e.toJson()).toList(),
      'derivatives': instance.derivatives.map((e) => e.toJson()).toList(),
    };
