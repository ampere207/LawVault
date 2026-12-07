// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compliance_report_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ComplianceReportSummaryCWProxy {
  ComplianceReportSummary blockers(int blockers);

  ComplianceReportSummary warnings(int warnings);

  ComplianceReportSummary info(int info);

  ComplianceReportSummary notEvaluated(int notEvaluated);

  ComplianceReportSummary passed(int passed);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ComplianceReportSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ComplianceReportSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  ComplianceReportSummary call({
    int blockers,
    int warnings,
    int info,
    int notEvaluated,
    int passed,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfComplianceReportSummary.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfComplianceReportSummary.copyWith.fieldName(...)`
class _$ComplianceReportSummaryCWProxyImpl
    implements _$ComplianceReportSummaryCWProxy {
  const _$ComplianceReportSummaryCWProxyImpl(this._value);

  final ComplianceReportSummary _value;

  @override
  ComplianceReportSummary blockers(int blockers) => this(blockers: blockers);

  @override
  ComplianceReportSummary warnings(int warnings) => this(warnings: warnings);

  @override
  ComplianceReportSummary info(int info) => this(info: info);

  @override
  ComplianceReportSummary notEvaluated(int notEvaluated) =>
      this(notEvaluated: notEvaluated);

  @override
  ComplianceReportSummary passed(int passed) => this(passed: passed);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ComplianceReportSummary(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ComplianceReportSummary(...).copyWith(id: 12, name: "My name")
  /// ````
  ComplianceReportSummary call({
    Object? blockers = const $CopyWithPlaceholder(),
    Object? warnings = const $CopyWithPlaceholder(),
    Object? info = const $CopyWithPlaceholder(),
    Object? notEvaluated = const $CopyWithPlaceholder(),
    Object? passed = const $CopyWithPlaceholder(),
  }) {
    return ComplianceReportSummary(
      blockers: blockers == const $CopyWithPlaceholder()
          ? _value.blockers
          // ignore: cast_nullable_to_non_nullable
          : blockers as int,
      warnings: warnings == const $CopyWithPlaceholder()
          ? _value.warnings
          // ignore: cast_nullable_to_non_nullable
          : warnings as int,
      info: info == const $CopyWithPlaceholder()
          ? _value.info
          // ignore: cast_nullable_to_non_nullable
          : info as int,
      notEvaluated: notEvaluated == const $CopyWithPlaceholder()
          ? _value.notEvaluated
          // ignore: cast_nullable_to_non_nullable
          : notEvaluated as int,
      passed: passed == const $CopyWithPlaceholder()
          ? _value.passed
          // ignore: cast_nullable_to_non_nullable
          : passed as int,
    );
  }
}

extension $ComplianceReportSummaryCopyWith on ComplianceReportSummary {
  /// Returns a callable class that can be used as follows: `instanceOfComplianceReportSummary.copyWith(...)` or like so:`instanceOfComplianceReportSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ComplianceReportSummaryCWProxy get copyWith =>
      _$ComplianceReportSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ComplianceReportSummary _$ComplianceReportSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ComplianceReportSummary', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'blockers',
      'warnings',
      'info',
      'notEvaluated',
      'passed',
    ],
  );
  final val = ComplianceReportSummary(
    blockers: $checkedConvert('blockers', (v) => (v as num).toInt()),
    warnings: $checkedConvert('warnings', (v) => (v as num).toInt()),
    info: $checkedConvert('info', (v) => (v as num).toInt()),
    notEvaluated: $checkedConvert('notEvaluated', (v) => (v as num).toInt()),
    passed: $checkedConvert('passed', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ComplianceReportSummaryToJson(
  ComplianceReportSummary instance,
) => <String, dynamic>{
  'blockers': instance.blockers,
  'warnings': instance.warnings,
  'info': instance.info,
  'notEvaluated': instance.notEvaluated,
  'passed': instance.passed,
};
