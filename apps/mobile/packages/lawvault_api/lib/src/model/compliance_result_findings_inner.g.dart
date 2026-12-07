// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compliance_result_findings_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ComplianceResultFindingsInnerCWProxy {
  ComplianceResultFindingsInner evidenceIds(List<String> evidenceIds);

  ComplianceResultFindingsInner taskIds(List<String> taskIds);

  ComplianceResultFindingsInner detail(String detail);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ComplianceResultFindingsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ComplianceResultFindingsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  ComplianceResultFindingsInner call({
    List<String> evidenceIds,
    List<String> taskIds,
    String detail,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfComplianceResultFindingsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfComplianceResultFindingsInner.copyWith.fieldName(...)`
class _$ComplianceResultFindingsInnerCWProxyImpl
    implements _$ComplianceResultFindingsInnerCWProxy {
  const _$ComplianceResultFindingsInnerCWProxyImpl(this._value);

  final ComplianceResultFindingsInner _value;

  @override
  ComplianceResultFindingsInner evidenceIds(List<String> evidenceIds) =>
      this(evidenceIds: evidenceIds);

  @override
  ComplianceResultFindingsInner taskIds(List<String> taskIds) =>
      this(taskIds: taskIds);

  @override
  ComplianceResultFindingsInner detail(String detail) => this(detail: detail);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ComplianceResultFindingsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ComplianceResultFindingsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  ComplianceResultFindingsInner call({
    Object? evidenceIds = const $CopyWithPlaceholder(),
    Object? taskIds = const $CopyWithPlaceholder(),
    Object? detail = const $CopyWithPlaceholder(),
  }) {
    return ComplianceResultFindingsInner(
      evidenceIds: evidenceIds == const $CopyWithPlaceholder()
          ? _value.evidenceIds
          // ignore: cast_nullable_to_non_nullable
          : evidenceIds as List<String>,
      taskIds: taskIds == const $CopyWithPlaceholder()
          ? _value.taskIds
          // ignore: cast_nullable_to_non_nullable
          : taskIds as List<String>,
      detail: detail == const $CopyWithPlaceholder()
          ? _value.detail
          // ignore: cast_nullable_to_non_nullable
          : detail as String,
    );
  }
}

extension $ComplianceResultFindingsInnerCopyWith
    on ComplianceResultFindingsInner {
  /// Returns a callable class that can be used as follows: `instanceOfComplianceResultFindingsInner.copyWith(...)` or like so:`instanceOfComplianceResultFindingsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ComplianceResultFindingsInnerCWProxy get copyWith =>
      _$ComplianceResultFindingsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ComplianceResultFindingsInner _$ComplianceResultFindingsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ComplianceResultFindingsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['evidenceIds', 'taskIds', 'detail']);
  final val = ComplianceResultFindingsInner(
    evidenceIds: $checkedConvert(
      'evidenceIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    taskIds: $checkedConvert(
      'taskIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    detail: $checkedConvert('detail', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ComplianceResultFindingsInnerToJson(
  ComplianceResultFindingsInner instance,
) => <String, dynamic>{
  'evidenceIds': instance.evidenceIds,
  'taskIds': instance.taskIds,
  'detail': instance.detail,
};
