// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_manifest_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierManifestItemsInnerCWProxy {
  DossierManifestItemsInner evidenceId(String evidenceId);

  DossierManifestItemsInner code(String code);

  DossierManifestItemsInner sha256(String sha256);

  DossierManifestItemsInner ledgerTx(String? ledgerTx);

  DossierManifestItemsInner custodyEvents(int custodyEvents);

  DossierManifestItemsInner lastCustodySeq(int lastCustodySeq);

  DossierManifestItemsInner anchor(DossierManifestItemsInnerAnchor? anchor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestItemsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestItemsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestItemsInner call({
    String evidenceId,
    String code,
    String sha256,
    String? ledgerTx,
    int custodyEvents,
    int lastCustodySeq,
    DossierManifestItemsInnerAnchor? anchor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossierManifestItemsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossierManifestItemsInner.copyWith.fieldName(...)`
class _$DossierManifestItemsInnerCWProxyImpl
    implements _$DossierManifestItemsInnerCWProxy {
  const _$DossierManifestItemsInnerCWProxyImpl(this._value);

  final DossierManifestItemsInner _value;

  @override
  DossierManifestItemsInner evidenceId(String evidenceId) =>
      this(evidenceId: evidenceId);

  @override
  DossierManifestItemsInner code(String code) => this(code: code);

  @override
  DossierManifestItemsInner sha256(String sha256) => this(sha256: sha256);

  @override
  DossierManifestItemsInner ledgerTx(String? ledgerTx) =>
      this(ledgerTx: ledgerTx);

  @override
  DossierManifestItemsInner custodyEvents(int custodyEvents) =>
      this(custodyEvents: custodyEvents);

  @override
  DossierManifestItemsInner lastCustodySeq(int lastCustodySeq) =>
      this(lastCustodySeq: lastCustodySeq);

  @override
  DossierManifestItemsInner anchor(DossierManifestItemsInnerAnchor? anchor) =>
      this(anchor: anchor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestItemsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestItemsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestItemsInner call({
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? ledgerTx = const $CopyWithPlaceholder(),
    Object? custodyEvents = const $CopyWithPlaceholder(),
    Object? lastCustodySeq = const $CopyWithPlaceholder(),
    Object? anchor = const $CopyWithPlaceholder(),
  }) {
    return DossierManifestItemsInner(
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String,
      ledgerTx: ledgerTx == const $CopyWithPlaceholder()
          ? _value.ledgerTx
          // ignore: cast_nullable_to_non_nullable
          : ledgerTx as String?,
      custodyEvents: custodyEvents == const $CopyWithPlaceholder()
          ? _value.custodyEvents
          // ignore: cast_nullable_to_non_nullable
          : custodyEvents as int,
      lastCustodySeq: lastCustodySeq == const $CopyWithPlaceholder()
          ? _value.lastCustodySeq
          // ignore: cast_nullable_to_non_nullable
          : lastCustodySeq as int,
      anchor: anchor == const $CopyWithPlaceholder()
          ? _value.anchor
          // ignore: cast_nullable_to_non_nullable
          : anchor as DossierManifestItemsInnerAnchor?,
    );
  }
}

extension $DossierManifestItemsInnerCopyWith on DossierManifestItemsInner {
  /// Returns a callable class that can be used as follows: `instanceOfDossierManifestItemsInner.copyWith(...)` or like so:`instanceOfDossierManifestItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierManifestItemsInnerCWProxy get copyWith =>
      _$DossierManifestItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DossierManifestItemsInner _$DossierManifestItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DossierManifestItemsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'evidenceId',
      'code',
      'sha256',
      'ledgerTx',
      'custodyEvents',
      'lastCustodySeq',
      'anchor',
    ],
  );
  final val = DossierManifestItemsInner(
    evidenceId: $checkedConvert('evidenceId', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    sha256: $checkedConvert('sha256', (v) => v as String),
    ledgerTx: $checkedConvert('ledgerTx', (v) => v as String?),
    custodyEvents: $checkedConvert('custodyEvents', (v) => (v as num).toInt()),
    lastCustodySeq: $checkedConvert(
      'lastCustodySeq',
      (v) => (v as num).toInt(),
    ),
    anchor: $checkedConvert(
      'anchor',
      (v) => v == null
          ? null
          : DossierManifestItemsInnerAnchor.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$DossierManifestItemsInnerToJson(
  DossierManifestItemsInner instance,
) => <String, dynamic>{
  'evidenceId': instance.evidenceId,
  'code': instance.code,
  'sha256': instance.sha256,
  'ledgerTx': instance.ledgerTx,
  'custodyEvents': instance.custodyEvents,
  'lastCustodySeq': instance.lastCustodySeq,
  'anchor': instance.anchor?.toJson(),
};
