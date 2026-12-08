// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merkle_step.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MerkleStepCWProxy {
  MerkleStep sibling(String sibling);

  MerkleStep position(MerkleStepPositionEnum position);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MerkleStep(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MerkleStep(...).copyWith(id: 12, name: "My name")
  /// ````
  MerkleStep call({String sibling, MerkleStepPositionEnum position});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMerkleStep.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMerkleStep.copyWith.fieldName(...)`
class _$MerkleStepCWProxyImpl implements _$MerkleStepCWProxy {
  const _$MerkleStepCWProxyImpl(this._value);

  final MerkleStep _value;

  @override
  MerkleStep sibling(String sibling) => this(sibling: sibling);

  @override
  MerkleStep position(MerkleStepPositionEnum position) =>
      this(position: position);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MerkleStep(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MerkleStep(...).copyWith(id: 12, name: "My name")
  /// ````
  MerkleStep call({
    Object? sibling = const $CopyWithPlaceholder(),
    Object? position = const $CopyWithPlaceholder(),
  }) {
    return MerkleStep(
      sibling: sibling == const $CopyWithPlaceholder()
          ? _value.sibling
          // ignore: cast_nullable_to_non_nullable
          : sibling as String,
      position: position == const $CopyWithPlaceholder()
          ? _value.position
          // ignore: cast_nullable_to_non_nullable
          : position as MerkleStepPositionEnum,
    );
  }
}

extension $MerkleStepCopyWith on MerkleStep {
  /// Returns a callable class that can be used as follows: `instanceOfMerkleStep.copyWith(...)` or like so:`instanceOfMerkleStep.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MerkleStepCWProxy get copyWith => _$MerkleStepCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MerkleStep _$MerkleStepFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MerkleStep', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['sibling', 'position']);
      final val = MerkleStep(
        sibling: $checkedConvert('sibling', (v) => v as String),
        position: $checkedConvert(
          'position',
          (v) => $enumDecode(_$MerkleStepPositionEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MerkleStepToJson(MerkleStep instance) =>
    <String, dynamic>{
      'sibling': instance.sibling,
      'position': _$MerkleStepPositionEnumEnumMap[instance.position]!,
    };

const _$MerkleStepPositionEnumEnumMap = {
  MerkleStepPositionEnum.left: 'left',
  MerkleStepPositionEnum.right: 'right',
};
