// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chain_step.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChainStepCWProxy {
  ChainStep evidenceId(String evidenceId);

  ChainStep code(String code);

  ChainStep time(String? time);

  ChainStep flags(List<String> flags);

  ChainStep via(ChainStepVia? via);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChainStep(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChainStep(...).copyWith(id: 12, name: "My name")
  /// ````
  ChainStep call({
    String evidenceId,
    String code,
    String? time,
    List<String> flags,
    ChainStepVia? via,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfChainStep.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfChainStep.copyWith.fieldName(...)`
class _$ChainStepCWProxyImpl implements _$ChainStepCWProxy {
  const _$ChainStepCWProxyImpl(this._value);

  final ChainStep _value;

  @override
  ChainStep evidenceId(String evidenceId) => this(evidenceId: evidenceId);

  @override
  ChainStep code(String code) => this(code: code);

  @override
  ChainStep time(String? time) => this(time: time);

  @override
  ChainStep flags(List<String> flags) => this(flags: flags);

  @override
  ChainStep via(ChainStepVia? via) => this(via: via);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ChainStep(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ChainStep(...).copyWith(id: 12, name: "My name")
  /// ````
  ChainStep call({
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? time = const $CopyWithPlaceholder(),
    Object? flags = const $CopyWithPlaceholder(),
    Object? via = const $CopyWithPlaceholder(),
  }) {
    return ChainStep(
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      time: time == const $CopyWithPlaceholder()
          ? _value.time
          // ignore: cast_nullable_to_non_nullable
          : time as String?,
      flags: flags == const $CopyWithPlaceholder()
          ? _value.flags
          // ignore: cast_nullable_to_non_nullable
          : flags as List<String>,
      via: via == const $CopyWithPlaceholder()
          ? _value.via
          // ignore: cast_nullable_to_non_nullable
          : via as ChainStepVia?,
    );
  }
}

extension $ChainStepCopyWith on ChainStep {
  /// Returns a callable class that can be used as follows: `instanceOfChainStep.copyWith(...)` or like so:`instanceOfChainStep.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChainStepCWProxy get copyWith => _$ChainStepCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChainStep _$ChainStepFromJson(Map<String, dynamic> json) => $checkedCreate(
  'ChainStep',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const ['evidenceId', 'code', 'time', 'flags', 'via'],
    );
    final val = ChainStep(
      evidenceId: $checkedConvert('evidenceId', (v) => v as String),
      code: $checkedConvert('code', (v) => v as String),
      time: $checkedConvert('time', (v) => v as String?),
      flags: $checkedConvert(
        'flags',
        (v) => (v as List<dynamic>).map((e) => e as String).toList(),
      ),
      via: $checkedConvert(
        'via',
        (v) =>
            v == null ? null : ChainStepVia.fromJson(v as Map<String, dynamic>),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$ChainStepToJson(ChainStep instance) => <String, dynamic>{
  'evidenceId': instance.evidenceId,
  'code': instance.code,
  'time': instance.time,
  'flags': instance.flags,
  'via': instance.via?.toJson(),
};
