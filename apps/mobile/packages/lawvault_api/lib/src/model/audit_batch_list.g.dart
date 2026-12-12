// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_batch_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditBatchListCWProxy {
  AuditBatchList items(List<AuditBatch> items);

  AuditBatchList unbatchedEvents(int unbatchedEvents);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchList(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchList call({List<AuditBatch> items, int unbatchedEvents});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAuditBatchList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAuditBatchList.copyWith.fieldName(...)`
class _$AuditBatchListCWProxyImpl implements _$AuditBatchListCWProxy {
  const _$AuditBatchListCWProxyImpl(this._value);

  final AuditBatchList _value;

  @override
  AuditBatchList items(List<AuditBatch> items) => this(items: items);

  @override
  AuditBatchList unbatchedEvents(int unbatchedEvents) =>
      this(unbatchedEvents: unbatchedEvents);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AuditBatchList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AuditBatchList(...).copyWith(id: 12, name: "My name")
  /// ````
  AuditBatchList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? unbatchedEvents = const $CopyWithPlaceholder(),
  }) {
    return AuditBatchList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AuditBatch>,
      unbatchedEvents: unbatchedEvents == const $CopyWithPlaceholder()
          ? _value.unbatchedEvents
          // ignore: cast_nullable_to_non_nullable
          : unbatchedEvents as int,
    );
  }
}

extension $AuditBatchListCopyWith on AuditBatchList {
  /// Returns a callable class that can be used as follows: `instanceOfAuditBatchList.copyWith(...)` or like so:`instanceOfAuditBatchList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditBatchListCWProxy get copyWith => _$AuditBatchListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditBatchList _$AuditBatchListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditBatchList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'unbatchedEvents']);
      final val = AuditBatchList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AuditBatch.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        unbatchedEvents: $checkedConvert(
          'unbatchedEvents',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AuditBatchListToJson(AuditBatchList instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'unbatchedEvents': instance.unbatchedEvents,
    };
