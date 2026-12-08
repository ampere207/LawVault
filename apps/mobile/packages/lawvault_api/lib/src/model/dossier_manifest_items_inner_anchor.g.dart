// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_manifest_items_inner_anchor.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierManifestItemsInnerAnchorCWProxy {
  DossierManifestItemsInnerAnchor batchId(int batchId);

  DossierManifestItemsInnerAnchor root(String root);

  DossierManifestItemsInnerAnchor network(
    DossierManifestItemsInnerAnchorNetworkEnum network,
  );

  DossierManifestItemsInnerAnchor tx(String? tx);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestItemsInnerAnchor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestItemsInnerAnchor(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestItemsInnerAnchor call({
    int batchId,
    String root,
    DossierManifestItemsInnerAnchorNetworkEnum network,
    String? tx,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossierManifestItemsInnerAnchor.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossierManifestItemsInnerAnchor.copyWith.fieldName(...)`
class _$DossierManifestItemsInnerAnchorCWProxyImpl
    implements _$DossierManifestItemsInnerAnchorCWProxy {
  const _$DossierManifestItemsInnerAnchorCWProxyImpl(this._value);

  final DossierManifestItemsInnerAnchor _value;

  @override
  DossierManifestItemsInnerAnchor batchId(int batchId) =>
      this(batchId: batchId);

  @override
  DossierManifestItemsInnerAnchor root(String root) => this(root: root);

  @override
  DossierManifestItemsInnerAnchor network(
    DossierManifestItemsInnerAnchorNetworkEnum network,
  ) => this(network: network);

  @override
  DossierManifestItemsInnerAnchor tx(String? tx) => this(tx: tx);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestItemsInnerAnchor(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestItemsInnerAnchor(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestItemsInnerAnchor call({
    Object? batchId = const $CopyWithPlaceholder(),
    Object? root = const $CopyWithPlaceholder(),
    Object? network = const $CopyWithPlaceholder(),
    Object? tx = const $CopyWithPlaceholder(),
  }) {
    return DossierManifestItemsInnerAnchor(
      batchId: batchId == const $CopyWithPlaceholder()
          ? _value.batchId
          // ignore: cast_nullable_to_non_nullable
          : batchId as int,
      root: root == const $CopyWithPlaceholder()
          ? _value.root
          // ignore: cast_nullable_to_non_nullable
          : root as String,
      network: network == const $CopyWithPlaceholder()
          ? _value.network
          // ignore: cast_nullable_to_non_nullable
          : network as DossierManifestItemsInnerAnchorNetworkEnum,
      tx: tx == const $CopyWithPlaceholder()
          ? _value.tx
          // ignore: cast_nullable_to_non_nullable
          : tx as String?,
    );
  }
}

extension $DossierManifestItemsInnerAnchorCopyWith
    on DossierManifestItemsInnerAnchor {
  /// Returns a callable class that can be used as follows: `instanceOfDossierManifestItemsInnerAnchor.copyWith(...)` or like so:`instanceOfDossierManifestItemsInnerAnchor.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierManifestItemsInnerAnchorCWProxy get copyWith =>
      _$DossierManifestItemsInnerAnchorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DossierManifestItemsInnerAnchor _$DossierManifestItemsInnerAnchorFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DossierManifestItemsInnerAnchor', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['batchId', 'root', 'network', 'tx']);
  final val = DossierManifestItemsInnerAnchor(
    batchId: $checkedConvert('batchId', (v) => (v as num).toInt()),
    root: $checkedConvert('root', (v) => v as String),
    network: $checkedConvert(
      'network',
      (v) =>
          $enumDecode(_$DossierManifestItemsInnerAnchorNetworkEnumEnumMap, v),
    ),
    tx: $checkedConvert('tx', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$DossierManifestItemsInnerAnchorToJson(
  DossierManifestItemsInnerAnchor instance,
) => <String, dynamic>{
  'batchId': instance.batchId,
  'root': instance.root,
  'network':
      _$DossierManifestItemsInnerAnchorNetworkEnumEnumMap[instance.network]!,
  'tx': instance.tx,
};

const _$DossierManifestItemsInnerAnchorNetworkEnumEnumMap = {
  DossierManifestItemsInnerAnchorNetworkEnum.polygonAmoy: 'polygon-amoy',
  DossierManifestItemsInnerAnchorNetworkEnum.opentimestamps: 'opentimestamps',
};
