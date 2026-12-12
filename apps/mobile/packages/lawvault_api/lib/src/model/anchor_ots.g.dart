// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anchor_ots.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnchorOtsCWProxy {
  AnchorOts bitcoinHeight(int? bitcoinHeight);

  AnchorOts checkedAt(DateTime? checkedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorOts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorOts(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorOts call({int? bitcoinHeight, DateTime? checkedAt});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnchorOts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnchorOts.copyWith.fieldName(...)`
class _$AnchorOtsCWProxyImpl implements _$AnchorOtsCWProxy {
  const _$AnchorOtsCWProxyImpl(this._value);

  final AnchorOts _value;

  @override
  AnchorOts bitcoinHeight(int? bitcoinHeight) =>
      this(bitcoinHeight: bitcoinHeight);

  @override
  AnchorOts checkedAt(DateTime? checkedAt) => this(checkedAt: checkedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorOts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorOts(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorOts call({
    Object? bitcoinHeight = const $CopyWithPlaceholder(),
    Object? checkedAt = const $CopyWithPlaceholder(),
  }) {
    return AnchorOts(
      bitcoinHeight: bitcoinHeight == const $CopyWithPlaceholder()
          ? _value.bitcoinHeight
          // ignore: cast_nullable_to_non_nullable
          : bitcoinHeight as int?,
      checkedAt: checkedAt == const $CopyWithPlaceholder()
          ? _value.checkedAt
          // ignore: cast_nullable_to_non_nullable
          : checkedAt as DateTime?,
    );
  }
}

extension $AnchorOtsCopyWith on AnchorOts {
  /// Returns a callable class that can be used as follows: `instanceOfAnchorOts.copyWith(...)` or like so:`instanceOfAnchorOts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnchorOtsCWProxy get copyWith => _$AnchorOtsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnchorOts _$AnchorOtsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnchorOts', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['bitcoinHeight', 'checkedAt']);
      final val = AnchorOts(
        bitcoinHeight: $checkedConvert(
          'bitcoinHeight',
          (v) => (v as num?)?.toInt(),
        ),
        checkedAt: $checkedConvert(
          'checkedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AnchorOtsToJson(AnchorOts instance) => <String, dynamic>{
  'bitcoinHeight': instance.bitcoinHeight,
  'checkedAt': instance.checkedAt?.toIso8601String(),
};
