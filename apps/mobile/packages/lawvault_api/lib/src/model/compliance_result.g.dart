// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compliance_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ComplianceResultCWProxy {
  ComplianceResult ruleId(String ruleId);

  ComplianceResult title(String title);

  ComplianceResult severity(ComplianceResultSeverityEnum severity);

  ComplianceResult status(ComplianceResultStatusEnum status);

  ComplianceResult legalRef(LegalRef? legalRef);

  ComplianceResult message(String message);

  ComplianceResult remediation(String remediation);

  ComplianceResult findings(List<ComplianceResultFindingsInner> findings);

  ComplianceResult verifiedByCounsel(bool verifiedByCounsel);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ComplianceResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ComplianceResult(...).copyWith(id: 12, name: "My name")
  /// ````
  ComplianceResult call({
    String ruleId,
    String title,
    ComplianceResultSeverityEnum severity,
    ComplianceResultStatusEnum status,
    LegalRef? legalRef,
    String message,
    String remediation,
    List<ComplianceResultFindingsInner> findings,
    bool verifiedByCounsel,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfComplianceResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfComplianceResult.copyWith.fieldName(...)`
class _$ComplianceResultCWProxyImpl implements _$ComplianceResultCWProxy {
  const _$ComplianceResultCWProxyImpl(this._value);

  final ComplianceResult _value;

  @override
  ComplianceResult ruleId(String ruleId) => this(ruleId: ruleId);

  @override
  ComplianceResult title(String title) => this(title: title);

  @override
  ComplianceResult severity(ComplianceResultSeverityEnum severity) =>
      this(severity: severity);

  @override
  ComplianceResult status(ComplianceResultStatusEnum status) =>
      this(status: status);

  @override
  ComplianceResult legalRef(LegalRef? legalRef) => this(legalRef: legalRef);

  @override
  ComplianceResult message(String message) => this(message: message);

  @override
  ComplianceResult remediation(String remediation) =>
      this(remediation: remediation);

  @override
  ComplianceResult findings(List<ComplianceResultFindingsInner> findings) =>
      this(findings: findings);

  @override
  ComplianceResult verifiedByCounsel(bool verifiedByCounsel) =>
      this(verifiedByCounsel: verifiedByCounsel);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ComplianceResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ComplianceResult(...).copyWith(id: 12, name: "My name")
  /// ````
  ComplianceResult call({
    Object? ruleId = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? severity = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? legalRef = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? remediation = const $CopyWithPlaceholder(),
    Object? findings = const $CopyWithPlaceholder(),
    Object? verifiedByCounsel = const $CopyWithPlaceholder(),
  }) {
    return ComplianceResult(
      ruleId: ruleId == const $CopyWithPlaceholder()
          ? _value.ruleId
          // ignore: cast_nullable_to_non_nullable
          : ruleId as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      severity: severity == const $CopyWithPlaceholder()
          ? _value.severity
          // ignore: cast_nullable_to_non_nullable
          : severity as ComplianceResultSeverityEnum,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as ComplianceResultStatusEnum,
      legalRef: legalRef == const $CopyWithPlaceholder()
          ? _value.legalRef
          // ignore: cast_nullable_to_non_nullable
          : legalRef as LegalRef?,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
      remediation: remediation == const $CopyWithPlaceholder()
          ? _value.remediation
          // ignore: cast_nullable_to_non_nullable
          : remediation as String,
      findings: findings == const $CopyWithPlaceholder()
          ? _value.findings
          // ignore: cast_nullable_to_non_nullable
          : findings as List<ComplianceResultFindingsInner>,
      verifiedByCounsel: verifiedByCounsel == const $CopyWithPlaceholder()
          ? _value.verifiedByCounsel
          // ignore: cast_nullable_to_non_nullable
          : verifiedByCounsel as bool,
    );
  }
}

extension $ComplianceResultCopyWith on ComplianceResult {
  /// Returns a callable class that can be used as follows: `instanceOfComplianceResult.copyWith(...)` or like so:`instanceOfComplianceResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ComplianceResultCWProxy get copyWith => _$ComplianceResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ComplianceResult _$ComplianceResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ComplianceResult', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'ruleId',
          'title',
          'severity',
          'status',
          'legalRef',
          'message',
          'remediation',
          'findings',
          'verifiedByCounsel',
        ],
      );
      final val = ComplianceResult(
        ruleId: $checkedConvert('ruleId', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        severity: $checkedConvert(
          'severity',
          (v) => $enumDecode(_$ComplianceResultSeverityEnumEnumMap, v),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$ComplianceResultStatusEnumEnumMap, v),
        ),
        legalRef: $checkedConvert(
          'legalRef',
          (v) =>
              v == null ? null : LegalRef.fromJson(v as Map<String, dynamic>),
        ),
        message: $checkedConvert('message', (v) => v as String),
        remediation: $checkedConvert('remediation', (v) => v as String),
        findings: $checkedConvert(
          'findings',
          (v) => (v as List<dynamic>)
              .map(
                (e) => ComplianceResultFindingsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        verifiedByCounsel: $checkedConvert(
          'verifiedByCounsel',
          (v) => v as bool,
        ),
      );
      return val;
    });

Map<String, dynamic> _$ComplianceResultToJson(ComplianceResult instance) =>
    <String, dynamic>{
      'ruleId': instance.ruleId,
      'title': instance.title,
      'severity': _$ComplianceResultSeverityEnumEnumMap[instance.severity]!,
      'status': _$ComplianceResultStatusEnumEnumMap[instance.status]!,
      'legalRef': instance.legalRef?.toJson(),
      'message': instance.message,
      'remediation': instance.remediation,
      'findings': instance.findings.map((e) => e.toJson()).toList(),
      'verifiedByCounsel': instance.verifiedByCounsel,
    };

const _$ComplianceResultSeverityEnumEnumMap = {
  ComplianceResultSeverityEnum.INFO: 'INFO',
  ComplianceResultSeverityEnum.WARN: 'WARN',
  ComplianceResultSeverityEnum.BLOCKER: 'BLOCKER',
};

const _$ComplianceResultStatusEnumEnumMap = {
  ComplianceResultStatusEnum.PASS: 'PASS',
  ComplianceResultStatusEnum.FLAG: 'FLAG',
  ComplianceResultStatusEnum.NOT_EVALUATED: 'NOT_EVALUATED',
};
