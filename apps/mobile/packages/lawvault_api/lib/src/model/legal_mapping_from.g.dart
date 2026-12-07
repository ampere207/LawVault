// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_mapping_from.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalMappingFromCWProxy {
  LegalMappingFrom act(String act);

  LegalMappingFrom section(String section);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalMappingFrom(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalMappingFrom(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalMappingFrom call({String act, String section});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalMappingFrom.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalMappingFrom.copyWith.fieldName(...)`
class _$LegalMappingFromCWProxyImpl implements _$LegalMappingFromCWProxy {
  const _$LegalMappingFromCWProxyImpl(this._value);

  final LegalMappingFrom _value;

  @override
  LegalMappingFrom act(String act) => this(act: act);

  @override
  LegalMappingFrom section(String section) => this(section: section);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalMappingFrom(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalMappingFrom(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalMappingFrom call({
    Object? act = const $CopyWithPlaceholder(),
    Object? section = const $CopyWithPlaceholder(),
  }) {
    return LegalMappingFrom(
      act: act == const $CopyWithPlaceholder()
          ? _value.act
          // ignore: cast_nullable_to_non_nullable
          : act as String,
      section: section == const $CopyWithPlaceholder()
          ? _value.section
          // ignore: cast_nullable_to_non_nullable
          : section as String,
    );
  }
}

extension $LegalMappingFromCopyWith on LegalMappingFrom {
  /// Returns a callable class that can be used as follows: `instanceOfLegalMappingFrom.copyWith(...)` or like so:`instanceOfLegalMappingFrom.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalMappingFromCWProxy get copyWith => _$LegalMappingFromCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalMappingFrom _$LegalMappingFromFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalMappingFrom', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['act', 'section']);
      final val = LegalMappingFrom(
        act: $checkedConvert('act', (v) => v as String),
        section: $checkedConvert('section', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$LegalMappingFromToJson(LegalMappingFrom instance) =>
    <String, dynamic>{'act': instance.act, 'section': instance.section};
