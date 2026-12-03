// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correlation_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CorrelationListCWProxy {
  CorrelationList items(List<CorrelationSuggestion> items);

  CorrelationList modelVersion(String? modelVersion);

  CorrelationList counts(CorrelationListCounts counts);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationList(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationList call({
    List<CorrelationSuggestion> items,
    String? modelVersion,
    CorrelationListCounts counts,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCorrelationList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCorrelationList.copyWith.fieldName(...)`
class _$CorrelationListCWProxyImpl implements _$CorrelationListCWProxy {
  const _$CorrelationListCWProxyImpl(this._value);

  final CorrelationList _value;

  @override
  CorrelationList items(List<CorrelationSuggestion> items) =>
      this(items: items);

  @override
  CorrelationList modelVersion(String? modelVersion) =>
      this(modelVersion: modelVersion);

  @override
  CorrelationList counts(CorrelationListCounts counts) => this(counts: counts);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationList(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? modelVersion = const $CopyWithPlaceholder(),
    Object? counts = const $CopyWithPlaceholder(),
  }) {
    return CorrelationList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CorrelationSuggestion>,
      modelVersion: modelVersion == const $CopyWithPlaceholder()
          ? _value.modelVersion
          // ignore: cast_nullable_to_non_nullable
          : modelVersion as String?,
      counts: counts == const $CopyWithPlaceholder()
          ? _value.counts
          // ignore: cast_nullable_to_non_nullable
          : counts as CorrelationListCounts,
    );
  }
}

extension $CorrelationListCopyWith on CorrelationList {
  /// Returns a callable class that can be used as follows: `instanceOfCorrelationList.copyWith(...)` or like so:`instanceOfCorrelationList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CorrelationListCWProxy get copyWith => _$CorrelationListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CorrelationList _$CorrelationListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CorrelationList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'modelVersion', 'counts']);
      final val = CorrelationList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    CorrelationSuggestion.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        modelVersion: $checkedConvert('modelVersion', (v) => v as String?),
        counts: $checkedConvert(
          'counts',
          (v) => CorrelationListCounts.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CorrelationListToJson(CorrelationList instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'modelVersion': instance.modelVersion,
      'counts': instance.counts.toJson(),
    };
