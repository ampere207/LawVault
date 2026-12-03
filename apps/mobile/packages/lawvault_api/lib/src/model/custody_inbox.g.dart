// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custody_inbox.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustodyInboxCWProxy {
  CustodyInbox incoming(List<CustodyInboxItem> incoming);

  CustodyInbox holding(List<CustodyInboxItem> holding);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyInbox(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyInbox(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyInbox call({
    List<CustodyInboxItem> incoming,
    List<CustodyInboxItem> holding,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustodyInbox.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustodyInbox.copyWith.fieldName(...)`
class _$CustodyInboxCWProxyImpl implements _$CustodyInboxCWProxy {
  const _$CustodyInboxCWProxyImpl(this._value);

  final CustodyInbox _value;

  @override
  CustodyInbox incoming(List<CustodyInboxItem> incoming) =>
      this(incoming: incoming);

  @override
  CustodyInbox holding(List<CustodyInboxItem> holding) =>
      this(holding: holding);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustodyInbox(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustodyInbox(...).copyWith(id: 12, name: "My name")
  /// ````
  CustodyInbox call({
    Object? incoming = const $CopyWithPlaceholder(),
    Object? holding = const $CopyWithPlaceholder(),
  }) {
    return CustodyInbox(
      incoming: incoming == const $CopyWithPlaceholder()
          ? _value.incoming
          // ignore: cast_nullable_to_non_nullable
          : incoming as List<CustodyInboxItem>,
      holding: holding == const $CopyWithPlaceholder()
          ? _value.holding
          // ignore: cast_nullable_to_non_nullable
          : holding as List<CustodyInboxItem>,
    );
  }
}

extension $CustodyInboxCopyWith on CustodyInbox {
  /// Returns a callable class that can be used as follows: `instanceOfCustodyInbox.copyWith(...)` or like so:`instanceOfCustodyInbox.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustodyInboxCWProxy get copyWith => _$CustodyInboxCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustodyInbox _$CustodyInboxFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustodyInbox', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['incoming', 'holding']);
      final val = CustodyInbox(
        incoming: $checkedConvert(
          'incoming',
          (v) => (v as List<dynamic>)
              .map((e) => CustodyInboxItem.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        holding: $checkedConvert(
          'holding',
          (v) => (v as List<dynamic>)
              .map((e) => CustodyInboxItem.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CustodyInboxToJson(CustodyInbox instance) =>
    <String, dynamic>{
      'incoming': instance.incoming.map((e) => e.toJson()).toList(),
      'holding': instance.holding.map((e) => e.toJson()).toList(),
    };
