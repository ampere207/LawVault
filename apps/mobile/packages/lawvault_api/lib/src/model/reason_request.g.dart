// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reason_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReasonRequestCWProxy {
  ReasonRequest reason(String reason);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ReasonRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ReasonRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  ReasonRequest call({String reason});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfReasonRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfReasonRequest.copyWith.fieldName(...)`
class _$ReasonRequestCWProxyImpl implements _$ReasonRequestCWProxy {
  const _$ReasonRequestCWProxyImpl(this._value);

  final ReasonRequest _value;

  @override
  ReasonRequest reason(String reason) => this(reason: reason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ReasonRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ReasonRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  ReasonRequest call({Object? reason = const $CopyWithPlaceholder()}) {
    return ReasonRequest(
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $ReasonRequestCopyWith on ReasonRequest {
  /// Returns a callable class that can be used as follows: `instanceOfReasonRequest.copyWith(...)` or like so:`instanceOfReasonRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReasonRequestCWProxy get copyWith => _$ReasonRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReasonRequest _$ReasonRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReasonRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reason']);
      final val = ReasonRequest(
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ReasonRequestToJson(ReasonRequest instance) =>
    <String, dynamic>{'reason': instance.reason};
