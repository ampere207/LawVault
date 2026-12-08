// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_action_one_of1.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotActionOneOf1CWProxy {
  CopilotActionOneOf1 kind(CopilotActionOneOf1KindEnum kind);

  CopilotActionOneOf1 label(String label);

  CopilotActionOneOf1 correlationId(String correlationId);

  CopilotActionOneOf1 ref(String ref);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotActionOneOf1(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotActionOneOf1(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotActionOneOf1 call({
    CopilotActionOneOf1KindEnum kind,
    String label,
    String correlationId,
    String ref,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotActionOneOf1.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotActionOneOf1.copyWith.fieldName(...)`
class _$CopilotActionOneOf1CWProxyImpl implements _$CopilotActionOneOf1CWProxy {
  const _$CopilotActionOneOf1CWProxyImpl(this._value);

  final CopilotActionOneOf1 _value;

  @override
  CopilotActionOneOf1 kind(CopilotActionOneOf1KindEnum kind) =>
      this(kind: kind);

  @override
  CopilotActionOneOf1 label(String label) => this(label: label);

  @override
  CopilotActionOneOf1 correlationId(String correlationId) =>
      this(correlationId: correlationId);

  @override
  CopilotActionOneOf1 ref(String ref) => this(ref: ref);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotActionOneOf1(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotActionOneOf1(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotActionOneOf1 call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? correlationId = const $CopyWithPlaceholder(),
    Object? ref = const $CopyWithPlaceholder(),
  }) {
    return CopilotActionOneOf1(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as CopilotActionOneOf1KindEnum,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      correlationId: correlationId == const $CopyWithPlaceholder()
          ? _value.correlationId
          // ignore: cast_nullable_to_non_nullable
          : correlationId as String,
      ref: ref == const $CopyWithPlaceholder()
          ? _value.ref
          // ignore: cast_nullable_to_non_nullable
          : ref as String,
    );
  }
}

extension $CopilotActionOneOf1CopyWith on CopilotActionOneOf1 {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotActionOneOf1.copyWith(...)` or like so:`instanceOfCopilotActionOneOf1.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotActionOneOf1CWProxy get copyWith =>
      _$CopilotActionOneOf1CWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotActionOneOf1 _$CopilotActionOneOf1FromJson(Map<String, dynamic> json) =>
    $checkedCreate('CopilotActionOneOf1', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['kind', 'label', 'correlationId', 'ref'],
      );
      final val = CopilotActionOneOf1(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$CopilotActionOneOf1KindEnumEnumMap, v),
        ),
        label: $checkedConvert('label', (v) => v as String),
        correlationId: $checkedConvert('correlationId', (v) => v as String),
        ref: $checkedConvert('ref', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CopilotActionOneOf1ToJson(
  CopilotActionOneOf1 instance,
) => <String, dynamic>{
  'kind': _$CopilotActionOneOf1KindEnumEnumMap[instance.kind]!,
  'label': instance.label,
  'correlationId': instance.correlationId,
  'ref': instance.ref,
};

const _$CopilotActionOneOf1KindEnumEnumMap = {
  CopilotActionOneOf1KindEnum.REVIEW_CORRELATION: 'REVIEW_CORRELATION',
};
