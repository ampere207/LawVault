// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_stream_event_one_of.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotStreamEventOneOfCWProxy {
  CopilotStreamEventOneOf type(CopilotStreamEventOneOfTypeEnum type);

  CopilotStreamEventOneOf stage(CopilotStreamEventOneOfStageEnum stage);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotStreamEventOneOf(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotStreamEventOneOf(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotStreamEventOneOf call({
    CopilotStreamEventOneOfTypeEnum type,
    CopilotStreamEventOneOfStageEnum stage,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotStreamEventOneOf.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotStreamEventOneOf.copyWith.fieldName(...)`
class _$CopilotStreamEventOneOfCWProxyImpl
    implements _$CopilotStreamEventOneOfCWProxy {
  const _$CopilotStreamEventOneOfCWProxyImpl(this._value);

  final CopilotStreamEventOneOf _value;

  @override
  CopilotStreamEventOneOf type(CopilotStreamEventOneOfTypeEnum type) =>
      this(type: type);

  @override
  CopilotStreamEventOneOf stage(CopilotStreamEventOneOfStageEnum stage) =>
      this(stage: stage);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotStreamEventOneOf(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotStreamEventOneOf(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotStreamEventOneOf call({
    Object? type = const $CopyWithPlaceholder(),
    Object? stage = const $CopyWithPlaceholder(),
  }) {
    return CopilotStreamEventOneOf(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as CopilotStreamEventOneOfTypeEnum,
      stage: stage == const $CopyWithPlaceholder()
          ? _value.stage
          // ignore: cast_nullable_to_non_nullable
          : stage as CopilotStreamEventOneOfStageEnum,
    );
  }
}

extension $CopilotStreamEventOneOfCopyWith on CopilotStreamEventOneOf {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotStreamEventOneOf.copyWith(...)` or like so:`instanceOfCopilotStreamEventOneOf.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotStreamEventOneOfCWProxy get copyWith =>
      _$CopilotStreamEventOneOfCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotStreamEventOneOf _$CopilotStreamEventOneOfFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CopilotStreamEventOneOf', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type', 'stage']);
  final val = CopilotStreamEventOneOf(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$CopilotStreamEventOneOfTypeEnumEnumMap, v),
    ),
    stage: $checkedConvert(
      'stage',
      (v) => $enumDecode(_$CopilotStreamEventOneOfStageEnumEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$CopilotStreamEventOneOfToJson(
  CopilotStreamEventOneOf instance,
) => <String, dynamic>{
  'type': _$CopilotStreamEventOneOfTypeEnumEnumMap[instance.type]!,
  'stage': _$CopilotStreamEventOneOfStageEnumEnumMap[instance.stage]!,
};

const _$CopilotStreamEventOneOfTypeEnumEnumMap = {
  CopilotStreamEventOneOfTypeEnum.status: 'status',
};

const _$CopilotStreamEventOneOfStageEnumEnumMap = {
  CopilotStreamEventOneOfStageEnum.RETRIEVING: 'RETRIEVING',
  CopilotStreamEventOneOfStageEnum.GENERATING: 'GENERATING',
  CopilotStreamEventOneOfStageEnum.VERIFYING: 'VERIFYING',
};
