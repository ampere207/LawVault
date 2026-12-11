// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_ack.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AlertAckCWProxy {
  AlertAck note(String? note);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertAck(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertAck(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertAck call({String? note});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAlertAck.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAlertAck.copyWith.fieldName(...)`
class _$AlertAckCWProxyImpl implements _$AlertAckCWProxy {
  const _$AlertAckCWProxyImpl(this._value);

  final AlertAck _value;

  @override
  AlertAck note(String? note) => this(note: note);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AlertAck(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AlertAck(...).copyWith(id: 12, name: "My name")
  /// ````
  AlertAck call({Object? note = const $CopyWithPlaceholder()}) {
    return AlertAck(
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $AlertAckCopyWith on AlertAck {
  /// Returns a callable class that can be used as follows: `instanceOfAlertAck.copyWith(...)` or like so:`instanceOfAlertAck.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AlertAckCWProxy get copyWith => _$AlertAckCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertAck _$AlertAckFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AlertAck', json, ($checkedConvert) {
      final val = AlertAck(note: $checkedConvert('note', (v) => v as String?));
      return val;
    });

Map<String, dynamic> _$AlertAckToJson(AlertAck instance) => <String, dynamic>{
  'note': ?instance.note,
};
