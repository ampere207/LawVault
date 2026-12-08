// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_copilot_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateCopilotSessionCWProxy {
  CreateCopilotSession caseId(String caseId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCopilotSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCopilotSession(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCopilotSession call({String caseId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateCopilotSession.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateCopilotSession.copyWith.fieldName(...)`
class _$CreateCopilotSessionCWProxyImpl
    implements _$CreateCopilotSessionCWProxy {
  const _$CreateCopilotSessionCWProxyImpl(this._value);

  final CreateCopilotSession _value;

  @override
  CreateCopilotSession caseId(String caseId) => this(caseId: caseId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCopilotSession(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCopilotSession(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCopilotSession call({Object? caseId = const $CopyWithPlaceholder()}) {
    return CreateCopilotSession(
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
    );
  }
}

extension $CreateCopilotSessionCopyWith on CreateCopilotSession {
  /// Returns a callable class that can be used as follows: `instanceOfCreateCopilotSession.copyWith(...)` or like so:`instanceOfCreateCopilotSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateCopilotSessionCWProxy get copyWith =>
      _$CreateCopilotSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateCopilotSession _$CreateCopilotSessionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateCopilotSession', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['caseId']);
  final val = CreateCopilotSession(
    caseId: $checkedConvert('caseId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CreateCopilotSessionToJson(
  CreateCopilotSession instance,
) => <String, dynamic>{'caseId': instance.caseId};
