// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_dossier_verification_ledger.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicDossierVerificationLedgerCWProxy {
  PublicDossierVerificationLedger state(
    PublicDossierVerificationLedgerStateEnum state,
  );

  PublicDossierVerificationLedger txId(String? txId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicDossierVerificationLedger(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicDossierVerificationLedger(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicDossierVerificationLedger call({
    PublicDossierVerificationLedgerStateEnum state,
    String? txId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicDossierVerificationLedger.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicDossierVerificationLedger.copyWith.fieldName(...)`
class _$PublicDossierVerificationLedgerCWProxyImpl
    implements _$PublicDossierVerificationLedgerCWProxy {
  const _$PublicDossierVerificationLedgerCWProxyImpl(this._value);

  final PublicDossierVerificationLedger _value;

  @override
  PublicDossierVerificationLedger state(
    PublicDossierVerificationLedgerStateEnum state,
  ) => this(state: state);

  @override
  PublicDossierVerificationLedger txId(String? txId) => this(txId: txId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicDossierVerificationLedger(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicDossierVerificationLedger(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicDossierVerificationLedger call({
    Object? state = const $CopyWithPlaceholder(),
    Object? txId = const $CopyWithPlaceholder(),
  }) {
    return PublicDossierVerificationLedger(
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as PublicDossierVerificationLedgerStateEnum,
      txId: txId == const $CopyWithPlaceholder()
          ? _value.txId
          // ignore: cast_nullable_to_non_nullable
          : txId as String?,
    );
  }
}

extension $PublicDossierVerificationLedgerCopyWith
    on PublicDossierVerificationLedger {
  /// Returns a callable class that can be used as follows: `instanceOfPublicDossierVerificationLedger.copyWith(...)` or like so:`instanceOfPublicDossierVerificationLedger.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicDossierVerificationLedgerCWProxy get copyWith =>
      _$PublicDossierVerificationLedgerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicDossierVerificationLedger _$PublicDossierVerificationLedgerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicDossierVerificationLedger', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['state', 'txId']);
  final val = PublicDossierVerificationLedger(
    state: $checkedConvert(
      'state',
      (v) => $enumDecode(_$PublicDossierVerificationLedgerStateEnumEnumMap, v),
    ),
    txId: $checkedConvert('txId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PublicDossierVerificationLedgerToJson(
  PublicDossierVerificationLedger instance,
) => <String, dynamic>{
  'state': _$PublicDossierVerificationLedgerStateEnumEnumMap[instance.state]!,
  'txId': instance.txId,
};

const _$PublicDossierVerificationLedgerStateEnumEnumMap = {
  PublicDossierVerificationLedgerStateEnum.CONFIRMED: 'CONFIRMED',
  PublicDossierVerificationLedgerStateEnum.DIFFERS: 'DIFFERS',
  PublicDossierVerificationLedgerStateEnum.UNAVAILABLE: 'UNAVAILABLE',
  PublicDossierVerificationLedgerStateEnum.NOT_REGISTERED: 'NOT_REGISTERED',
};
