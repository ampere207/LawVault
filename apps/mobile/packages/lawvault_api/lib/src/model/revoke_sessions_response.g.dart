// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revoke_sessions_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RevokeSessionsResponseCWProxy {
  RevokeSessionsResponse revoked(int revoked);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RevokeSessionsResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RevokeSessionsResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RevokeSessionsResponse call({int revoked});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRevokeSessionsResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRevokeSessionsResponse.copyWith.fieldName(...)`
class _$RevokeSessionsResponseCWProxyImpl
    implements _$RevokeSessionsResponseCWProxy {
  const _$RevokeSessionsResponseCWProxyImpl(this._value);

  final RevokeSessionsResponse _value;

  @override
  RevokeSessionsResponse revoked(int revoked) => this(revoked: revoked);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RevokeSessionsResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RevokeSessionsResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RevokeSessionsResponse call({
    Object? revoked = const $CopyWithPlaceholder(),
  }) {
    return RevokeSessionsResponse(
      revoked: revoked == const $CopyWithPlaceholder()
          ? _value.revoked
          // ignore: cast_nullable_to_non_nullable
          : revoked as int,
    );
  }
}

extension $RevokeSessionsResponseCopyWith on RevokeSessionsResponse {
  /// Returns a callable class that can be used as follows: `instanceOfRevokeSessionsResponse.copyWith(...)` or like so:`instanceOfRevokeSessionsResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RevokeSessionsResponseCWProxy get copyWith =>
      _$RevokeSessionsResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RevokeSessionsResponse _$RevokeSessionsResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RevokeSessionsResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['revoked']);
  final val = RevokeSessionsResponse(
    revoked: $checkedConvert('revoked', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$RevokeSessionsResponseToJson(
  RevokeSessionsResponse instance,
) => <String, dynamic>{'revoked': instance.revoked};
