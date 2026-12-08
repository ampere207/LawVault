// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ScanRequestCWProxy {
  ScanRequest kind(ScanRequestKindEnum kind);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ScanRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ScanRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  ScanRequest call({ScanRequestKindEnum kind});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfScanRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfScanRequest.copyWith.fieldName(...)`
class _$ScanRequestCWProxyImpl implements _$ScanRequestCWProxy {
  const _$ScanRequestCWProxyImpl(this._value);

  final ScanRequest _value;

  @override
  ScanRequest kind(ScanRequestKindEnum kind) => this(kind: kind);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ScanRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ScanRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  ScanRequest call({Object? kind = const $CopyWithPlaceholder()}) {
    return ScanRequest(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as ScanRequestKindEnum,
    );
  }
}

extension $ScanRequestCopyWith on ScanRequest {
  /// Returns a callable class that can be used as follows: `instanceOfScanRequest.copyWith(...)` or like so:`instanceOfScanRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ScanRequestCWProxy get copyWith => _$ScanRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ScanRequest _$ScanRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ScanRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['kind']);
      final val = ScanRequest(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$ScanRequestKindEnumEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ScanRequestToJson(ScanRequest instance) =>
    <String, dynamic>{'kind': _$ScanRequestKindEnumEnumMap[instance.kind]!};

const _$ScanRequestKindEnumEnumMap = {
  ScanRequestKindEnum.AVAILABILITY: 'AVAILABILITY',
  ScanRequestKindEnum.INTEGRITY: 'INTEGRITY',
};
