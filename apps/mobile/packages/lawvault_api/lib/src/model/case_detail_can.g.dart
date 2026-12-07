// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_detail_can.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseDetailCanCWProxy {
  CaseDetailCan manageMembers(bool manageMembers);

  CaseDetailCan upload(bool upload);

  CaseDetailCan edit(bool edit);

  CaseDetailCan viewCompliance(bool viewCompliance);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseDetailCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseDetailCan(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseDetailCan call({
    bool manageMembers,
    bool upload,
    bool edit,
    bool viewCompliance,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseDetailCan.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseDetailCan.copyWith.fieldName(...)`
class _$CaseDetailCanCWProxyImpl implements _$CaseDetailCanCWProxy {
  const _$CaseDetailCanCWProxyImpl(this._value);

  final CaseDetailCan _value;

  @override
  CaseDetailCan manageMembers(bool manageMembers) =>
      this(manageMembers: manageMembers);

  @override
  CaseDetailCan upload(bool upload) => this(upload: upload);

  @override
  CaseDetailCan edit(bool edit) => this(edit: edit);

  @override
  CaseDetailCan viewCompliance(bool viewCompliance) =>
      this(viewCompliance: viewCompliance);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseDetailCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseDetailCan(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseDetailCan call({
    Object? manageMembers = const $CopyWithPlaceholder(),
    Object? upload = const $CopyWithPlaceholder(),
    Object? edit = const $CopyWithPlaceholder(),
    Object? viewCompliance = const $CopyWithPlaceholder(),
  }) {
    return CaseDetailCan(
      manageMembers: manageMembers == const $CopyWithPlaceholder()
          ? _value.manageMembers
          // ignore: cast_nullable_to_non_nullable
          : manageMembers as bool,
      upload: upload == const $CopyWithPlaceholder()
          ? _value.upload
          // ignore: cast_nullable_to_non_nullable
          : upload as bool,
      edit: edit == const $CopyWithPlaceholder()
          ? _value.edit
          // ignore: cast_nullable_to_non_nullable
          : edit as bool,
      viewCompliance: viewCompliance == const $CopyWithPlaceholder()
          ? _value.viewCompliance
          // ignore: cast_nullable_to_non_nullable
          : viewCompliance as bool,
    );
  }
}

extension $CaseDetailCanCopyWith on CaseDetailCan {
  /// Returns a callable class that can be used as follows: `instanceOfCaseDetailCan.copyWith(...)` or like so:`instanceOfCaseDetailCan.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseDetailCanCWProxy get copyWith => _$CaseDetailCanCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseDetailCan _$CaseDetailCanFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaseDetailCan', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'manageMembers',
          'upload',
          'edit',
          'viewCompliance',
        ],
      );
      final val = CaseDetailCan(
        manageMembers: $checkedConvert('manageMembers', (v) => v as bool),
        upload: $checkedConvert('upload', (v) => v as bool),
        edit: $checkedConvert('edit', (v) => v as bool),
        viewCompliance: $checkedConvert('viewCompliance', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CaseDetailCanToJson(CaseDetailCan instance) =>
    <String, dynamic>{
      'manageMembers': instance.manageMembers,
      'upload': instance.upload,
      'edit': instance.edit,
      'viewCompliance': instance.viewCompliance,
    };
