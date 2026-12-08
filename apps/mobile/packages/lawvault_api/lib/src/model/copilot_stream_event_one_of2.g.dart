// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_stream_event_one_of2.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotStreamEventOneOf2CWProxy {
  CopilotStreamEventOneOf2 type(CopilotStreamEventOneOf2TypeEnum type);

  CopilotStreamEventOneOf2 code(String code);

  CopilotStreamEventOneOf2 title(String title);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotStreamEventOneOf2(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotStreamEventOneOf2(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotStreamEventOneOf2 call({
    CopilotStreamEventOneOf2TypeEnum type,
    String code,
    String title,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotStreamEventOneOf2.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotStreamEventOneOf2.copyWith.fieldName(...)`
class _$CopilotStreamEventOneOf2CWProxyImpl
    implements _$CopilotStreamEventOneOf2CWProxy {
  const _$CopilotStreamEventOneOf2CWProxyImpl(this._value);

  final CopilotStreamEventOneOf2 _value;

  @override
  CopilotStreamEventOneOf2 type(CopilotStreamEventOneOf2TypeEnum type) =>
      this(type: type);

  @override
  CopilotStreamEventOneOf2 code(String code) => this(code: code);

  @override
  CopilotStreamEventOneOf2 title(String title) => this(title: title);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotStreamEventOneOf2(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotStreamEventOneOf2(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotStreamEventOneOf2 call({
    Object? type = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
  }) {
    return CopilotStreamEventOneOf2(
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as CopilotStreamEventOneOf2TypeEnum,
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

extension $CopilotStreamEventOneOf2CopyWith on CopilotStreamEventOneOf2 {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotStreamEventOneOf2.copyWith(...)` or like so:`instanceOfCopilotStreamEventOneOf2.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotStreamEventOneOf2CWProxy get copyWith =>
      _$CopilotStreamEventOneOf2CWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotStreamEventOneOf2 _$CopilotStreamEventOneOf2FromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CopilotStreamEventOneOf2', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type', 'code', 'title']);
  final val = CopilotStreamEventOneOf2(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(_$CopilotStreamEventOneOf2TypeEnumEnumMap, v),
    ),
    code: $checkedConvert('code', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CopilotStreamEventOneOf2ToJson(
  CopilotStreamEventOneOf2 instance,
) => <String, dynamic>{
  'type': _$CopilotStreamEventOneOf2TypeEnumEnumMap[instance.type]!,
  'code': instance.code,
  'title': instance.title,
};

const _$CopilotStreamEventOneOf2TypeEnumEnumMap = {
  CopilotStreamEventOneOf2TypeEnum.error: 'error',
};
