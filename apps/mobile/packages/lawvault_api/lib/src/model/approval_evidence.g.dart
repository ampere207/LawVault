// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval_evidence.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ApprovalEvidenceCWProxy {
  ApprovalEvidence id(String id);

  ApprovalEvidence code(String code);

  ApprovalEvidence title(String title);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalEvidence(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalEvidence(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalEvidence call({String id, String code, String title});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfApprovalEvidence.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfApprovalEvidence.copyWith.fieldName(...)`
class _$ApprovalEvidenceCWProxyImpl implements _$ApprovalEvidenceCWProxy {
  const _$ApprovalEvidenceCWProxyImpl(this._value);

  final ApprovalEvidence _value;

  @override
  ApprovalEvidence id(String id) => this(id: id);

  @override
  ApprovalEvidence code(String code) => this(code: code);

  @override
  ApprovalEvidence title(String title) => this(title: title);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ApprovalEvidence(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ApprovalEvidence(...).copyWith(id: 12, name: "My name")
  /// ````
  ApprovalEvidence call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
  }) {
    return ApprovalEvidence(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
    );
  }
}

extension $ApprovalEvidenceCopyWith on ApprovalEvidence {
  /// Returns a callable class that can be used as follows: `instanceOfApprovalEvidence.copyWith(...)` or like so:`instanceOfApprovalEvidence.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ApprovalEvidenceCWProxy get copyWith => _$ApprovalEvidenceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApprovalEvidence _$ApprovalEvidenceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ApprovalEvidence', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'code', 'title']);
      final val = ApprovalEvidence(
        id: $checkedConvert('id', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ApprovalEvidenceToJson(ApprovalEvidence instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'title': instance.title,
    };
