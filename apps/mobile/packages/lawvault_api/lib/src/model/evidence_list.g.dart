// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EvidenceListCWProxy {
  EvidenceList items(List<EvidenceSummary> items);

  EvidenceList nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceList(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceList call({List<EvidenceSummary> items, String? nextCursor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEvidenceList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEvidenceList.copyWith.fieldName(...)`
class _$EvidenceListCWProxyImpl implements _$EvidenceListCWProxy {
  const _$EvidenceListCWProxyImpl(this._value);

  final EvidenceList _value;

  @override
  EvidenceList items(List<EvidenceSummary> items) => this(items: items);

  @override
  EvidenceList nextCursor(String? nextCursor) => this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceList(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return EvidenceList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<EvidenceSummary>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $EvidenceListCopyWith on EvidenceList {
  /// Returns a callable class that can be used as follows: `instanceOfEvidenceList.copyWith(...)` or like so:`instanceOfEvidenceList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EvidenceListCWProxy get copyWith => _$EvidenceListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EvidenceList _$EvidenceListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EvidenceList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = EvidenceList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => EvidenceSummary.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$EvidenceListToJson(EvidenceList instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
