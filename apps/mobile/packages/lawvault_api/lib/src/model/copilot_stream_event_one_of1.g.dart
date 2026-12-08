// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_stream_event_one_of1.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotStreamEventOneOf1CWProxy {
  CopilotStreamEventOneOf1 type(CopilotStreamEventOneOf1TypeEnum type);

  CopilotStreamEventOneOf1 message(CopilotMessage message);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotStreamEventOneOf1(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotStreamEventOneOf1(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotStreamEventOneOf1 call({
    CopilotStreamEventOneOf1TypeEnum type,
    CopilotMessage message,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotStreamEventOneOf1.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotStreamEventOneOf1.copyWith.fieldName(...)`
class _$CopilotStreamEventOneOf1CWProxyImpl
    implements _$CopilotStreamEventOneOf1CWProxy {
  const _$CopilotStreamEventOneOf1CWProxyImpl(this._value);

  final CopilotStreamEventOneOf1 _value;

  @override
  CopilotStreamEventOneOf1 type(CopilotStreamEventOneOf1TypeEnum type) =>
      this(type: type);

  @override
  CopilotStreamEventOneOf1 message(CopilotMessage message) =>
      this(message: message);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotStreamEventOneOf1(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotStreamEventOneOf1(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotStreamEventOneOf1 call({
    Object? type = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
  }) {
    return CopilotStreamEventOneOf1(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as CopilotStreamEventOneOf1TypeEnum,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as CopilotMessage,
    );
  }
}

extension $CopilotStreamEventOneOf1CopyWith on CopilotStreamEventOneOf1 {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotStreamEventOneOf1.copyWith(...)` or like so:`instanceOfCopilotStreamEventOneOf1.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotStreamEventOneOf1CWProxy get copyWith =>
      _$CopilotStreamEventOneOf1CWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotStreamEventOneOf1 _$CopilotStreamEventOneOf1FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CopilotStreamEventOneOf1', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type', 'message']);
  final val = CopilotStreamEventOneOf1(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$CopilotStreamEventOneOf1TypeEnumEnumMap, v),
    ),
    message: $checkedConvert(
      'message',
      (v) => CopilotMessage.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$CopilotStreamEventOneOf1ToJson(
  CopilotStreamEventOneOf1 instance,
) => <String, dynamic>{
  'type': _$CopilotStreamEventOneOf1TypeEnumEnumMap[instance.type]!,
  'message': instance.message.toJson(),
};

const _$CopilotStreamEventOneOf1TypeEnumEnumMap = {
  CopilotStreamEventOneOf1TypeEnum.answer: 'answer',
};
