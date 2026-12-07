// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compliance_report.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ComplianceReportCWProxy {
  ComplianceReport caseId(String caseId);

  ComplianceReport ruleSet(String ruleSet);

  ComplianceReport evaluatedAt(DateTime evaluatedAt);

  ComplianceReport summary(ComplianceReportSummary summary);

  ComplianceReport results(List<ComplianceResult> results);

  ComplianceReport notice(String notice);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ComplianceReport(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ComplianceReport(...).copyWith(id: 12, name: "My name")
  /// ````
  ComplianceReport call({
    String caseId,
    String ruleSet,
    DateTime evaluatedAt,
    ComplianceReportSummary summary,
    List<ComplianceResult> results,
    String notice,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfComplianceReport.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfComplianceReport.copyWith.fieldName(...)`
class _$ComplianceReportCWProxyImpl implements _$ComplianceReportCWProxy {
  const _$ComplianceReportCWProxyImpl(this._value);

  final ComplianceReport _value;

  @override
  ComplianceReport caseId(String caseId) => this(caseId: caseId);

  @override
  ComplianceReport ruleSet(String ruleSet) => this(ruleSet: ruleSet);

  @override
  ComplianceReport evaluatedAt(DateTime evaluatedAt) =>
      this(evaluatedAt: evaluatedAt);

  @override
  ComplianceReport summary(ComplianceReportSummary summary) =>
      this(summary: summary);

  @override
  ComplianceReport results(List<ComplianceResult> results) =>
      this(results: results);

  @override
  ComplianceReport notice(String notice) => this(notice: notice);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ComplianceReport(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ComplianceReport(...).copyWith(id: 12, name: "My name")
  /// ````
  ComplianceReport call({
    Object? caseId = const $CopyWithPlaceholder(),
    Object? ruleSet = const $CopyWithPlaceholder(),
    Object? evaluatedAt = const $CopyWithPlaceholder(),
    Object? summary = const $CopyWithPlaceholder(),
    Object? results = const $CopyWithPlaceholder(),
    Object? notice = const $CopyWithPlaceholder(),
  }) {
    return ComplianceReport(
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
      ruleSet: ruleSet == const $CopyWithPlaceholder()
          ? _value.ruleSet
          // ignore: cast_nullable_to_non_nullable
          : ruleSet as String,
      evaluatedAt: evaluatedAt == const $CopyWithPlaceholder()
          ? _value.evaluatedAt
          // ignore: cast_nullable_to_non_nullable
          : evaluatedAt as DateTime,
      summary: summary == const $CopyWithPlaceholder()
          ? _value.summary
          // ignore: cast_nullable_to_non_nullable
          : summary as ComplianceReportSummary,
      results: results == const $CopyWithPlaceholder()
          ? _value.results
          // ignore: cast_nullable_to_non_nullable
          : results as List<ComplianceResult>,
      notice: notice == const $CopyWithPlaceholder()
          ? _value.notice
          // ignore: cast_nullable_to_non_nullable
          : notice as String,
    );
  }
}

extension $ComplianceReportCopyWith on ComplianceReport {
  /// Returns a callable class that can be used as follows: `instanceOfComplianceReport.copyWith(...)` or like so:`instanceOfComplianceReport.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ComplianceReportCWProxy get copyWith => _$ComplianceReportCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ComplianceReport _$ComplianceReportFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ComplianceReport', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'caseId',
          'ruleSet',
          'evaluatedAt',
          'summary',
          'results',
          'notice',
        ],
      );
      final val = ComplianceReport(
        caseId: $checkedConvert('caseId', (v) => v as String),
        ruleSet: $checkedConvert('ruleSet', (v) => v as String),
        evaluatedAt: $checkedConvert(
          'evaluatedAt',
          (v) => DateTime.parse(v as String),
        ),
        summary: $checkedConvert(
          'summary',
          (v) => ComplianceReportSummary.fromJson(v as Map<String, dynamic>),
        ),
        results: $checkedConvert(
          'results',
          (v) => (v as List<dynamic>)
              .map((e) => ComplianceResult.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        notice: $checkedConvert('notice', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ComplianceReportToJson(ComplianceReport instance) =>
    <String, dynamic>{
      'caseId': instance.caseId,
      'ruleSet': instance.ruleSet,
      'evaluatedAt': instance.evaluatedAt.toIso8601String(),
      'summary': instance.summary.toJson(),
      'results': instance.results.map((e) => e.toJson()).toList(),
      'notice': instance.notice,
    };
