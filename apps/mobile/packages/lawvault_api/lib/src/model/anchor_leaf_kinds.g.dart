// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anchor_leaf_kinds.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnchorLeafKindsCWProxy {
  AnchorLeafKinds custody(int custody);

  AnchorLeafKinds dossier(int dossier);

  AnchorLeafKinds auditBatch(int auditBatch);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorLeafKinds(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorLeafKinds(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorLeafKinds call({int custody, int dossier, int auditBatch});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnchorLeafKinds.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnchorLeafKinds.copyWith.fieldName(...)`
class _$AnchorLeafKindsCWProxyImpl implements _$AnchorLeafKindsCWProxy {
  const _$AnchorLeafKindsCWProxyImpl(this._value);

  final AnchorLeafKinds _value;

  @override
  AnchorLeafKinds custody(int custody) => this(custody: custody);

  @override
  AnchorLeafKinds dossier(int dossier) => this(dossier: dossier);

  @override
  AnchorLeafKinds auditBatch(int auditBatch) => this(auditBatch: auditBatch);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorLeafKinds(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorLeafKinds(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorLeafKinds call({
    Object? custody = const $CopyWithPlaceholder(),
    Object? dossier = const $CopyWithPlaceholder(),
    Object? auditBatch = const $CopyWithPlaceholder(),
  }) {
    return AnchorLeafKinds(
      custody: custody == const $CopyWithPlaceholder()
          ? _value.custody
          // ignore: cast_nullable_to_non_nullable
          : custody as int,
      dossier: dossier == const $CopyWithPlaceholder()
          ? _value.dossier
          // ignore: cast_nullable_to_non_nullable
          : dossier as int,
      auditBatch: auditBatch == const $CopyWithPlaceholder()
          ? _value.auditBatch
          // ignore: cast_nullable_to_non_nullable
          : auditBatch as int,
    );
  }
}

extension $AnchorLeafKindsCopyWith on AnchorLeafKinds {
  /// Returns a callable class that can be used as follows: `instanceOfAnchorLeafKinds.copyWith(...)` or like so:`instanceOfAnchorLeafKinds.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnchorLeafKindsCWProxy get copyWith => _$AnchorLeafKindsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnchorLeafKinds _$AnchorLeafKindsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnchorLeafKinds', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['custody', 'dossier', 'auditBatch'],
      );
      final val = AnchorLeafKinds(
        custody: $checkedConvert('custody', (v) => (v as num).toInt()),
        dossier: $checkedConvert('dossier', (v) => (v as num).toInt()),
        auditBatch: $checkedConvert('auditBatch', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AnchorLeafKindsToJson(AnchorLeafKinds instance) =>
    <String, dynamic>{
      'custody': instance.custody,
      'dossier': instance.dossier,
      'auditBatch': instance.auditBatch,
    };
