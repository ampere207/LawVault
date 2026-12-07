// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_mapping.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LegalMappingCWProxy {
  LegalMapping from(LegalMappingFrom from);

  LegalMapping targets(List<LegalMappingTargetsInner> targets);

  LegalMapping source_(LegalMappingSource? source_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalMapping(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalMapping(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalMapping call({
    LegalMappingFrom from,
    List<LegalMappingTargetsInner> targets,
    LegalMappingSource? source_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLegalMapping.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLegalMapping.copyWith.fieldName(...)`
class _$LegalMappingCWProxyImpl implements _$LegalMappingCWProxy {
  const _$LegalMappingCWProxyImpl(this._value);

  final LegalMapping _value;

  @override
  LegalMapping from(LegalMappingFrom from) => this(from: from);

  @override
  LegalMapping targets(List<LegalMappingTargetsInner> targets) =>
      this(targets: targets);

  @override
  LegalMapping source_(LegalMappingSource? source_) => this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LegalMapping(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LegalMapping(...).copyWith(id: 12, name: "My name")
  /// ````
  LegalMapping call({
    Object? from = const $CopyWithPlaceholder(),
    Object? targets = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return LegalMapping(
      from: from == const $CopyWithPlaceholder()
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as LegalMappingFrom,
      targets: targets == const $CopyWithPlaceholder()
          ? _value.targets
          // ignore: cast_nullable_to_non_nullable
          : targets as List<LegalMappingTargetsInner>,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as LegalMappingSource?,
    );
  }
}

extension $LegalMappingCopyWith on LegalMapping {
  /// Returns a callable class that can be used as follows: `instanceOfLegalMapping.copyWith(...)` or like so:`instanceOfLegalMapping.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LegalMappingCWProxy get copyWith => _$LegalMappingCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalMapping _$LegalMappingFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LegalMapping', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['from', 'targets', 'source']);
      final val = LegalMapping(
        from: $checkedConvert(
          'from',
          (v) => LegalMappingFrom.fromJson(v as Map<String, dynamic>),
        ),
        targets: $checkedConvert(
          'targets',
          (v) => (v as List<dynamic>)
              .map(
                (e) => LegalMappingTargetsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        source_: $checkedConvert(
          'source',
          (v) => v == null
              ? null
              : LegalMappingSource.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$LegalMappingToJson(LegalMapping instance) =>
    <String, dynamic>{
      'from': instance.from.toJson(),
      'targets': instance.targets.map((e) => e.toJson()).toList(),
      'source': instance.source_?.toJson(),
    };
