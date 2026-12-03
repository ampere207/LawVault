// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_claim.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TimeClaimCWProxy {
  TimeClaim value(DateTime value);

  TimeClaim source_(TimeClaimSource_Enum source_);

  TimeClaim uncertaintySec(int? uncertaintySec);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TimeClaim(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TimeClaim(...).copyWith(id: 12, name: "My name")
  /// ````
  TimeClaim call({
    DateTime value,
    TimeClaimSource_Enum source_,
    int? uncertaintySec,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTimeClaim.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTimeClaim.copyWith.fieldName(...)`
class _$TimeClaimCWProxyImpl implements _$TimeClaimCWProxy {
  const _$TimeClaimCWProxyImpl(this._value);

  final TimeClaim _value;

  @override
  TimeClaim value(DateTime value) => this(value: value);

  @override
  TimeClaim source_(TimeClaimSource_Enum source_) => this(source_: source_);

  @override
  TimeClaim uncertaintySec(int? uncertaintySec) =>
      this(uncertaintySec: uncertaintySec);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TimeClaim(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TimeClaim(...).copyWith(id: 12, name: "My name")
  /// ````
  TimeClaim call({
    Object? value = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? uncertaintySec = const $CopyWithPlaceholder(),
  }) {
    return TimeClaim(
      value: value == const $CopyWithPlaceholder()
          ? _value.value
          // ignore: cast_nullable_to_non_nullable
          : value as DateTime,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as TimeClaimSource_Enum,
      uncertaintySec: uncertaintySec == const $CopyWithPlaceholder()
          ? _value.uncertaintySec
          // ignore: cast_nullable_to_non_nullable
          : uncertaintySec as int?,
    );
  }
}

extension $TimeClaimCopyWith on TimeClaim {
  /// Returns a callable class that can be used as follows: `instanceOfTimeClaim.copyWith(...)` or like so:`instanceOfTimeClaim.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TimeClaimCWProxy get copyWith => _$TimeClaimCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TimeClaim _$TimeClaimFromJson(Map<String, dynamic> json) => $checkedCreate(
  'TimeClaim',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['value', 'source', 'uncertaintySec']);
    final val = TimeClaim(
      value: $checkedConvert('value', (v) => DateTime.parse(v as String)),
      source_: $checkedConvert(
        'source',
        (v) => $enumDecode(_$TimeClaimSource_EnumEnumMap, v),
      ),
      uncertaintySec: $checkedConvert(
        'uncertaintySec',
        (v) => (v as num?)?.toInt(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {'source_': 'source'},
);

Map<String, dynamic> _$TimeClaimToJson(TimeClaim instance) => <String, dynamic>{
  'value': instance.value.toIso8601String(),
  'source': _$TimeClaimSource_EnumEnumMap[instance.source_]!,
  'uncertaintySec': instance.uncertaintySec,
};

const _$TimeClaimSource_EnumEnumMap = {
  TimeClaimSource_Enum.DEVICE: 'DEVICE',
  TimeClaimSource_Enum.SERVER: 'SERVER',
  TimeClaimSource_Enum.TSA: 'TSA',
  TimeClaimSource_Enum.LEDGER: 'LEDGER',
  TimeClaimSource_Enum.EXIF: 'EXIF',
  TimeClaimSource_Enum.MANUAL: 'MANUAL',
  TimeClaimSource_Enum.EXTERNAL: 'EXTERNAL',
};
