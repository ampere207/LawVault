// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_verification_ledger.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicVerificationLedgerCWProxy {
  PublicVerificationLedger state(PublicVerificationLedgerStateEnum state);

  PublicVerificationLedger txId(String? txId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicVerificationLedger(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicVerificationLedger(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicVerificationLedger call({
    PublicVerificationLedgerStateEnum state,
    String? txId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicVerificationLedger.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicVerificationLedger.copyWith.fieldName(...)`
class _$PublicVerificationLedgerCWProxyImpl
    implements _$PublicVerificationLedgerCWProxy {
  const _$PublicVerificationLedgerCWProxyImpl(this._value);

  final PublicVerificationLedger _value;

  @override
  PublicVerificationLedger state(PublicVerificationLedgerStateEnum state) =>
      this(state: state);

  @override
  PublicVerificationLedger txId(String? txId) => this(txId: txId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicVerificationLedger(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicVerificationLedger(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicVerificationLedger call({
    Object? state = const $CopyWithPlaceholder(),
    Object? txId = const $CopyWithPlaceholder(),
  }) {
    return PublicVerificationLedger(
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as PublicVerificationLedgerStateEnum,
      txId: txId == const $CopyWithPlaceholder()
          ? _value.txId
          // ignore: cast_nullable_to_non_nullable
          : txId as String?,
    );
  }
}

extension $PublicVerificationLedgerCopyWith on PublicVerificationLedger {
  /// Returns a callable class that can be used as follows: `instanceOfPublicVerificationLedger.copyWith(...)` or like so:`instanceOfPublicVerificationLedger.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicVerificationLedgerCWProxy get copyWith =>
      _$PublicVerificationLedgerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicVerificationLedger _$PublicVerificationLedgerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicVerificationLedger', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['state', 'txId']);
  final val = PublicVerificationLedger(
    state: $checkedConvert(
      'state',
      (v) => $enumDecode(_$PublicVerificationLedgerStateEnumEnumMap, v),
    ),
    txId: $checkedConvert('txId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PublicVerificationLedgerToJson(
  PublicVerificationLedger instance,
) => <String, dynamic>{
  'state': _$PublicVerificationLedgerStateEnumEnumMap[instance.state]!,
  'txId': instance.txId,
};

const _$PublicVerificationLedgerStateEnumEnumMap = {
  PublicVerificationLedgerStateEnum.CONFIRMED: 'CONFIRMED',
  PublicVerificationLedgerStateEnum.DIFFERS: 'DIFFERS',
  PublicVerificationLedgerStateEnum.UNAVAILABLE: 'UNAVAILABLE',
  PublicVerificationLedgerStateEnum.NOT_REGISTERED: 'NOT_REGISTERED',
};
