// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'correlation_rescore.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CorrelationRescoreCWProxy {
  CorrelationRescore queued(bool queued);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationRescore(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationRescore(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationRescore call({bool queued});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCorrelationRescore.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCorrelationRescore.copyWith.fieldName(...)`
class _$CorrelationRescoreCWProxyImpl implements _$CorrelationRescoreCWProxy {
  const _$CorrelationRescoreCWProxyImpl(this._value);

  final CorrelationRescore _value;

  @override
  CorrelationRescore queued(bool queued) => this(queued: queued);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CorrelationRescore(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CorrelationRescore(...).copyWith(id: 12, name: "My name")
  /// ````
  CorrelationRescore call({Object? queued = const $CopyWithPlaceholder()}) {
    return CorrelationRescore(
      queued: queued == const $CopyWithPlaceholder()
          ? _value.queued
          // ignore: cast_nullable_to_non_nullable
          : queued as bool,
    );
  }
}

extension $CorrelationRescoreCopyWith on CorrelationRescore {
  /// Returns a callable class that can be used as follows: `instanceOfCorrelationRescore.copyWith(...)` or like so:`instanceOfCorrelationRescore.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CorrelationRescoreCWProxy get copyWith =>
      _$CorrelationRescoreCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CorrelationRescore _$CorrelationRescoreFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CorrelationRescore', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['queued']);
      final val = CorrelationRescore(
        queued: $checkedConvert('queued', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$CorrelationRescoreToJson(CorrelationRescore instance) =>
    <String, dynamic>{'queued': instance.queued};
