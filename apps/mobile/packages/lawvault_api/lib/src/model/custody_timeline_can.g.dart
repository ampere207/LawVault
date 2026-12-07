// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_timeline_can.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyTimelineCanCWProxy {
  CustodyTimelineCan initiateTransfer(bool initiateTransfer);

  CustodyTimelineCan accept(bool accept);

  CustodyTimelineCan reject(bool reject);

  CustodyTimelineCan cancel(bool cancel);

  CustodyTimelineCan setLegalHold(bool setLegalHold);

  CustodyTimelineCan releaseLegalHold(bool releaseLegalHold);

  CustodyTimelineCan dispose(bool dispose);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimelineCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimelineCan(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimelineCan call({
    bool initiateTransfer,
    bool accept,
    bool reject,
    bool cancel,
    bool setLegalHold,
    bool releaseLegalHold,
    bool dispose,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyTimelineCan.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyTimelineCan.copyWith.fieldName(...)`
class _$CustodyTimelineCanCWProxyImpl implements _$CustodyTimelineCanCWProxy {
  const _$CustodyTimelineCanCWProxyImpl(this._value);

  final CustodyTimelineCan _value;

  @override
  CustodyTimelineCan initiateTransfer(bool initiateTransfer) =>
      this(initiateTransfer: initiateTransfer);

  @override
  CustodyTimelineCan accept(bool accept) => this(accept: accept);

  @override
  CustodyTimelineCan reject(bool reject) => this(reject: reject);

  @override
  CustodyTimelineCan cancel(bool cancel) => this(cancel: cancel);

  @override
  CustodyTimelineCan setLegalHold(bool setLegalHold) =>
      this(setLegalHold: setLegalHold);

  @override
  CustodyTimelineCan releaseLegalHold(bool releaseLegalHold) =>
      this(releaseLegalHold: releaseLegalHold);

  @override
  CustodyTimelineCan dispose(bool dispose) => this(dispose: dispose);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyTimelineCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyTimelineCan(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyTimelineCan call({
    Object? initiateTransfer = const $CopyWithPlaceholder(),
    Object? accept = const $CopyWithPlaceholder(),
    Object? reject = const $CopyWithPlaceholder(),
    Object? cancel = const $CopyWithPlaceholder(),
    Object? setLegalHold = const $CopyWithPlaceholder(),
    Object? releaseLegalHold = const $CopyWithPlaceholder(),
    Object? dispose = const $CopyWithPlaceholder(),
  }) {
    return CustodyTimelineCan(
      initiateTransfer: initiateTransfer == const $CopyWithPlaceholder()
          ? _value.initiateTransfer
          // ignore: cast_nullable_to_non_nullable
          : initiateTransfer as bool,
      accept: accept == const $CopyWithPlaceholder()
          ? _value.accept
          // ignore: cast_nullable_to_non_nullable
          : accept as bool,
      reject: reject == const $CopyWithPlaceholder()
          ? _value.reject
          // ignore: cast_nullable_to_non_nullable
          : reject as bool,
      cancel: cancel == const $CopyWithPlaceholder()
          ? _value.cancel
          // ignore: cast_nullable_to_non_nullable
          : cancel as bool,
      setLegalHold: setLegalHold == const $CopyWithPlaceholder()
          ? _value.setLegalHold
          // ignore: cast_nullable_to_non_nullable
          : setLegalHold as bool,
      releaseLegalHold: releaseLegalHold == const $CopyWithPlaceholder()
          ? _value.releaseLegalHold
          // ignore: cast_nullable_to_non_nullable
          : releaseLegalHold as bool,
      dispose: dispose == const $CopyWithPlaceholder()
          ? _value.dispose
          // ignore: cast_nullable_to_non_nullable
          : dispose as bool,
    );
  }
}

extension $CustodyTimelineCanCopyWith on CustodyTimelineCan {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyTimelineCan.copyWith(...)` or like so:`instanceOfCustodyTimelineCan.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyTimelineCanCWProxy get copyWith =>
      _$CustodyTimelineCanCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyTimelineCan _$CustodyTimelineCanFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustodyTimelineCan', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'initiateTransfer',
          'accept',
          'reject',
          'cancel',
          'setLegalHold',
          'releaseLegalHold',
          'dispose',
        ],
      );
      final val = CustodyTimelineCan(
        initiateTransfer: $checkedConvert('initiateTransfer', (v) => v as bool),
        accept: $checkedConvert('accept', (v) => v as bool),
        reject: $checkedConvert('reject', (v) => v as bool),
        cancel: $checkedConvert('cancel', (v) => v as bool),
        setLegalHold: $checkedConvert('setLegalHold', (v) => v as bool),
        releaseLegalHold: $checkedConvert('releaseLegalHold', (v) => v as bool),
        dispose: $checkedConvert('dispose', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CustodyTimelineCanToJson(CustodyTimelineCan instance) =>
    <String, dynamic>{
      'initiateTransfer': instance.initiateTransfer,
      'accept': instance.accept,
      'reject': instance.reject,
      'cancel': instance.cancel,
      'setLegalHold': instance.setLegalHold,
      'releaseLegalHold': instance.releaseLegalHold,
      'dispose': instance.dispose,
    };
