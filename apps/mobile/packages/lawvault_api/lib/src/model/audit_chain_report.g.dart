// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_chain_report.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditChainReportCWProxy {
  AuditChainReport checked(int checked);

  AuditChainReport valid(bool valid);

  AuditChainReport firstBrokenSeq(String? firstBrokenSeq);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditChainReport(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditChainReport(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditChainReport call({int checked, bool valid, String? firstBrokenSeq});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditChainReport.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditChainReport.copyWith.fieldName(...)`
class _$AuditChainReportCWProxyImpl implements _$AuditChainReportCWProxy {
  const _$AuditChainReportCWProxyImpl(this._value);

  final AuditChainReport _value;

  @override
  AuditChainReport checked(int checked) => this(checked: checked);

  @override
  AuditChainReport valid(bool valid) => this(valid: valid);

  @override
  AuditChainReport firstBrokenSeq(String? firstBrokenSeq) =>
      this(firstBrokenSeq: firstBrokenSeq);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditChainReport(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditChainReport(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditChainReport call({
    Object? checked = const $CopyWithPlaceholder(),
    Object? valid = const $CopyWithPlaceholder(),
    Object? firstBrokenSeq = const $CopyWithPlaceholder(),
  }) {
    return AuditChainReport(
      checked: checked == const $CopyWithPlaceholder()
          ? _value.checked
          // ignore: cast_nullable_to_non_nullable
          : checked as int,
      valid: valid == const $CopyWithPlaceholder()
          ? _value.valid
          // ignore: cast_nullable_to_non_nullable
          : valid as bool,
      firstBrokenSeq: firstBrokenSeq == const $CopyWithPlaceholder()
          ? _value.firstBrokenSeq
          // ignore: cast_nullable_to_non_nullable
          : firstBrokenSeq as String?,
    );
  }
}

extension $AuditChainReportCopyWith on AuditChainReport {
  /// Returns a callable class that can be used as follows: `instanceOfAuditChainReport.copyWith(...)` or like so:`instanceOfAuditChainReport.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditChainReportCWProxy get copyWith => _$AuditChainReportCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditChainReport _$AuditChainReportFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditChainReport', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['checked', 'valid', 'firstBrokenSeq'],
      );
      final val = AuditChainReport(
        checked: $checkedConvert('checked', (v) => (v as num).toInt()),
        valid: $checkedConvert('valid', (v) => v as bool),
        firstBrokenSeq: $checkedConvert('firstBrokenSeq', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AuditChainReportToJson(AuditChainReport instance) =>
    <String, dynamic>{
      'checked': instance.checked,
      'valid': instance.valid,
      'firstBrokenSeq': instance.firstBrokenSeq,
    };
