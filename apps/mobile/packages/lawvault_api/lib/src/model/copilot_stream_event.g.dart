// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_stream_event.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotStreamEventCWProxy {
  CopilotStreamEvent type(CopilotStreamEventTypeEnum type);

  CopilotStreamEvent stage(CopilotStreamEventStageEnum stage);

  CopilotStreamEvent message(CopilotMessage message);

  CopilotStreamEvent code(String code);

  CopilotStreamEvent title(String title);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotStreamEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotStreamEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotStreamEvent call({
    CopilotStreamEventTypeEnum type,
    CopilotStreamEventStageEnum stage,
    CopilotMessage message,
    String code,
    String title,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotStreamEvent.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotStreamEvent.copyWith.fieldName(...)`
class _$CopilotStreamEventCWProxyImpl implements _$CopilotStreamEventCWProxy {
  const _$CopilotStreamEventCWProxyImpl(this._value);

  final CopilotStreamEvent _value;

  @override
  CopilotStreamEvent type(CopilotStreamEventTypeEnum type) => this(type: type);

  @override
  CopilotStreamEvent stage(CopilotStreamEventStageEnum stage) =>
      this(stage: stage);

  @override
  CopilotStreamEvent message(CopilotMessage message) => this(message: message);

  @override
  CopilotStreamEvent code(String code) => this(code: code);

  @override
  CopilotStreamEvent title(String title) => this(title: title);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotStreamEvent(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotStreamEvent(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotStreamEvent call({
    Object? type = const $CopyWithPlaceholder(),
    Object? stage = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
  }) {
    return CopilotStreamEvent(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as CopilotStreamEventTypeEnum,
      stage: stage == const $CopyWithPlaceholder()
          ? _value.stage
          // ignore: cast_nullable_to_non_nullable
          : stage as CopilotStreamEventStageEnum,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as CopilotMessage,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
    );
  }
}

extension $CopilotStreamEventCopyWith on CopilotStreamEvent {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotStreamEvent.copyWith(...)` or like so:`instanceOfCopilotStreamEvent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotStreamEventCWProxy get copyWith =>
      _$CopilotStreamEventCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotStreamEvent _$CopilotStreamEventFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CopilotStreamEvent', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'stage', 'message', 'code', 'title'],
      );
      final val = CopilotStreamEvent(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$CopilotStreamEventTypeEnumEnumMap, v),
        ),
        stage: $checkedConvert(
          'stage',
          (v) => $enumDecode(_$CopilotStreamEventStageEnumEnumMap, v),
        ),
        message: $checkedConvert(
          'message',
          (v) => CopilotMessage.fromJson(v as Map<String, dynamic>),
        ),
        code: $checkedConvert('code', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CopilotStreamEventToJson(CopilotStreamEvent instance) =>
    <String, dynamic>{
      'type': _$CopilotStreamEventTypeEnumEnumMap[instance.type]!,
      'stage': _$CopilotStreamEventStageEnumEnumMap[instance.stage]!,
      'message': instance.message.toJson(),
      'code': instance.code,
      'title': instance.title,
    };

const _$CopilotStreamEventTypeEnumEnumMap = {
  CopilotStreamEventTypeEnum.status: 'status',
  CopilotStreamEventTypeEnum.answer: 'answer',
  CopilotStreamEventTypeEnum.error: 'error',
};

const _$CopilotStreamEventStageEnumEnumMap = {
  CopilotStreamEventStageEnum.RETRIEVING: 'RETRIEVING',
  CopilotStreamEventStageEnum.GENERATING: 'GENERATING',
  CopilotStreamEventStageEnum.VERIFYING: 'VERIFYING',
};
