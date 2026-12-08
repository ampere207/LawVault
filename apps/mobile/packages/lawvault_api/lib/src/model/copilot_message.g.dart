// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_message.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotMessageCWProxy {
  CopilotMessage id(String id);

  CopilotMessage role(CopilotMessageRoleEnum role);

  CopilotMessage text(String? text);

  CopilotMessage answer(CopilotAnswer? answer);

  CopilotMessage createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotMessage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotMessage(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotMessage call({
    String id,
    CopilotMessageRoleEnum role,
    String? text,
    CopilotAnswer? answer,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotMessage.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotMessage.copyWith.fieldName(...)`
class _$CopilotMessageCWProxyImpl implements _$CopilotMessageCWProxy {
  const _$CopilotMessageCWProxyImpl(this._value);

  final CopilotMessage _value;

  @override
  CopilotMessage id(String id) => this(id: id);

  @override
  CopilotMessage role(CopilotMessageRoleEnum role) => this(role: role);

  @override
  CopilotMessage text(String? text) => this(text: text);

  @override
  CopilotMessage answer(CopilotAnswer? answer) => this(answer: answer);

  @override
  CopilotMessage createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotMessage(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotMessage(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotMessage call({
    Object? id = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
    Object? answer = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return CopilotMessage(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as CopilotMessageRoleEnum,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String?,
      answer: answer == const $CopyWithPlaceholder()
          ? _value.answer
          // ignore: cast_nullable_to_non_nullable
          : answer as CopilotAnswer?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $CopilotMessageCopyWith on CopilotMessage {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotMessage.copyWith(...)` or like so:`instanceOfCopilotMessage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotMessageCWProxy get copyWith => _$CopilotMessageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotMessage _$CopilotMessageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CopilotMessage', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'role', 'text', 'answer', 'createdAt'],
  );
  final val = CopilotMessage(
    id: $checkedConvert('id', (v) => v as String),
    role: $checkedConvert(
      'role',
      (v) => $enumDecode(_$CopilotMessageRoleEnumEnumMap, v),
    ),
    text: $checkedConvert('text', (v) => v as String?),
    answer: $checkedConvert(
      'answer',
      (v) =>
          v == null ? null : CopilotAnswer.fromJson(v as Map<String, dynamic>),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CopilotMessageToJson(CopilotMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'role': _$CopilotMessageRoleEnumEnumMap[instance.role]!,
      'text': instance.text,
      'answer': instance.answer?.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$CopilotMessageRoleEnumEnumMap = {
  CopilotMessageRoleEnum.USER: 'USER',
  CopilotMessageRoleEnum.ASSISTANT: 'ASSISTANT',
};
