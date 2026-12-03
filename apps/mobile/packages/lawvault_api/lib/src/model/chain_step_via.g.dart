// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chain_step_via.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChainStepViaCWProxy {
  ChainStepVia suggestionId(String? suggestionId);

  ChainStepVia relation(String relation);

  ChainStepVia status(String status);

  ChainStepVia confidence(num confidence);

  ChainStepVia reasons(List<String> reasons);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChainStepVia(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChainStepVia(...).copyWith(id: 12, name: "My name")
  /// ````
  ChainStepVia call({
    String? suggestionId,
    String relation,
    String status,
    num confidence,
    List<String> reasons,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChainStepVia.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChainStepVia.copyWith.fieldName(...)`
class _$ChainStepViaCWProxyImpl implements _$ChainStepViaCWProxy {
  const _$ChainStepViaCWProxyImpl(this._value);

  final ChainStepVia _value;

  @override
  ChainStepVia suggestionId(String? suggestionId) =>
      this(suggestionId: suggestionId);

  @override
  ChainStepVia relation(String relation) => this(relation: relation);

  @override
  ChainStepVia status(String status) => this(status: status);

  @override
  ChainStepVia confidence(num confidence) => this(confidence: confidence);

  @override
  ChainStepVia reasons(List<String> reasons) => this(reasons: reasons);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChainStepVia(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChainStepVia(...).copyWith(id: 12, name: "My name")
  /// ````
  ChainStepVia call({
    Object? suggestionId = const $CopyWithPlaceholder(),
    Object? relation = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? confidence = const $CopyWithPlaceholder(),
    Object? reasons = const $CopyWithPlaceholder(),
  }) {
    return ChainStepVia(
      suggestionId: suggestionId == const $CopyWithPlaceholder()
          ? _value.suggestionId
          // ignore: cast_nullable_to_non_nullable
          : suggestionId as String?,
      relation: relation == const $CopyWithPlaceholder()
          ? _value.relation
          // ignore: cast_nullable_to_non_nullable
          : relation as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as String,
      confidence: confidence == const $CopyWithPlaceholder()
          ? _value.confidence
          // ignore: cast_nullable_to_non_nullable
          : confidence as num,
      reasons: reasons == const $CopyWithPlaceholder()
          ? _value.reasons
          // ignore: cast_nullable_to_non_nullable
          : reasons as List<String>,
    );
  }
}

extension $ChainStepViaCopyWith on ChainStepVia {
  /// Returns a callable class that can be used as follows: `instanceOfChainStepVia.copyWith(...)` or like so:`instanceOfChainStepVia.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChainStepViaCWProxy get copyWith => _$ChainStepViaCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChainStepVia _$ChainStepViaFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ChainStepVia', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'suggestionId',
          'relation',
          'status',
          'confidence',
          'reasons',
        ],
      );
      final val = ChainStepVia(
        suggestionId: $checkedConvert('suggestionId', (v) => v as String?),
        relation: $checkedConvert('relation', (v) => v as String),
        status: $checkedConvert('status', (v) => v as String),
        confidence: $checkedConvert('confidence', (v) => v as num),
        reasons: $checkedConvert(
          'reasons',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ChainStepViaToJson(ChainStepVia instance) =>
    <String, dynamic>{
      'suggestionId': instance.suggestionId,
      'relation': instance.relation,
      'status': instance.status,
      'confidence': instance.confidence,
      'reasons': instance.reasons,
    };
