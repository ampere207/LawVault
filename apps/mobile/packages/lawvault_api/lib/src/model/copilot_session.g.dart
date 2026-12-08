// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotSessionCWProxy {
  CopilotSession id(String id);

  CopilotSession caseId(String caseId);

  CopilotSession caseCode(String caseCode);

  CopilotSession createdAt(DateTime createdAt);

  CopilotSession messages(List<CopilotMessage> messages);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotSession(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotSession call({
    String id,
    String caseId,
    String caseCode,
    DateTime createdAt,
    List<CopilotMessage> messages,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotSession.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotSession.copyWith.fieldName(...)`
class _$CopilotSessionCWProxyImpl implements _$CopilotSessionCWProxy {
  const _$CopilotSessionCWProxyImpl(this._value);

  final CopilotSession _value;

  @override
  CopilotSession id(String id) => this(id: id);

  @override
  CopilotSession caseId(String caseId) => this(caseId: caseId);

  @override
  CopilotSession caseCode(String caseCode) => this(caseCode: caseCode);

  @override
  CopilotSession createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  CopilotSession messages(List<CopilotMessage> messages) =>
      this(messages: messages);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotSession(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotSession call({
    Object? id = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? caseCode = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? messages = const $CopyWithPlaceholder(),
  }) {
    return CopilotSession(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
      caseCode: caseCode == const $CopyWithPlaceholder()
          ? _value.caseCode
          // ignore: cast_nullable_to_non_nullable
          : caseCode as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      messages: messages == const $CopyWithPlaceholder()
          ? _value.messages
          // ignore: cast_nullable_to_non_nullable
          : messages as List<CopilotMessage>,
    );
  }
}

extension $CopilotSessionCopyWith on CopilotSession {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotSession.copyWith(...)` or like so:`instanceOfCopilotSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotSessionCWProxy get copyWith => _$CopilotSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotSession _$CopilotSessionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CopilotSession', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'caseId', 'caseCode', 'createdAt', 'messages'],
  );
  final val = CopilotSession(
    id: $checkedConvert('id', (v) => v as String),
    caseId: $checkedConvert('caseId', (v) => v as String),
    caseCode: $checkedConvert('caseCode', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    messages: $checkedConvert(
      'messages',
      (v) => (v as List<dynamic>)
          .map((e) => CopilotMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CopilotSessionToJson(CopilotSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'caseId': instance.caseId,
      'caseCode': instance.caseCode,
      'createdAt': instance.createdAt.toIso8601String(),
      'messages': instance.messages.map((e) => e.toJson()).toList(),
    };
