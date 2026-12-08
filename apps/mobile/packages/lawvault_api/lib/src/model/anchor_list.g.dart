// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anchor_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnchorListCWProxy {
  AnchorList items(List<Anchor> items);

  AnchorList mode(AnchorListModeEnum mode);

  AnchorList intervalSeconds(int intervalSeconds);

  AnchorList unanchoredEvents(int unanchoredEvents);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorList(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorList call({
    List<Anchor> items,
    AnchorListModeEnum mode,
    int intervalSeconds,
    int unanchoredEvents,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnchorList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnchorList.copyWith.fieldName(...)`
class _$AnchorListCWProxyImpl implements _$AnchorListCWProxy {
  const _$AnchorListCWProxyImpl(this._value);

  final AnchorList _value;

  @override
  AnchorList items(List<Anchor> items) => this(items: items);

  @override
  AnchorList mode(AnchorListModeEnum mode) => this(mode: mode);

  @override
  AnchorList intervalSeconds(int intervalSeconds) =>
      this(intervalSeconds: intervalSeconds);

  @override
  AnchorList unanchoredEvents(int unanchoredEvents) =>
      this(unanchoredEvents: unanchoredEvents);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorList(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? mode = const $CopyWithPlaceholder(),
    Object? intervalSeconds = const $CopyWithPlaceholder(),
    Object? unanchoredEvents = const $CopyWithPlaceholder(),
  }) {
    return AnchorList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Anchor>,
      mode: mode == const $CopyWithPlaceholder()
          ? _value.mode
          // ignore: cast_nullable_to_non_nullable
          : mode as AnchorListModeEnum,
      intervalSeconds: intervalSeconds == const $CopyWithPlaceholder()
          ? _value.intervalSeconds
          // ignore: cast_nullable_to_non_nullable
          : intervalSeconds as int,
      unanchoredEvents: unanchoredEvents == const $CopyWithPlaceholder()
          ? _value.unanchoredEvents
          // ignore: cast_nullable_to_non_nullable
          : unanchoredEvents as int,
    );
  }
}

extension $AnchorListCopyWith on AnchorList {
  /// Returns a callable class that can be used as follows: `instanceOfAnchorList.copyWith(...)` or like so:`instanceOfAnchorList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnchorListCWProxy get copyWith => _$AnchorListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnchorList _$AnchorListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnchorList', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'items',
          'mode',
          'intervalSeconds',
          'unanchoredEvents',
        ],
      );
      final val = AnchorList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Anchor.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        mode: $checkedConvert(
          'mode',
          (v) => $enumDecode(_$AnchorListModeEnumEnumMap, v),
        ),
        intervalSeconds: $checkedConvert(
          'intervalSeconds',
          (v) => (v as num).toInt(),
        ),
        unanchoredEvents: $checkedConvert(
          'unanchoredEvents',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AnchorListToJson(AnchorList instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'mode': _$AnchorListModeEnumEnumMap[instance.mode]!,
      'intervalSeconds': instance.intervalSeconds,
      'unanchoredEvents': instance.unanchoredEvents,
    };

const _$AnchorListModeEnumEnumMap = {
  AnchorListModeEnum.noop: 'noop',
  AnchorListModeEnum.amoy: 'amoy',
  AnchorListModeEnum.ots: 'ots',
};
