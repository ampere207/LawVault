// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_action_one_of.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotActionOneOfCWProxy {
  CopilotActionOneOf kind(CopilotActionOneOfKindEnum kind);

  CopilotActionOneOf label(String label);

  CopilotActionOneOf evidenceId(String evidenceId);

  CopilotActionOneOf ref(String ref);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotActionOneOf(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotActionOneOf(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotActionOneOf call({
    CopilotActionOneOfKindEnum kind,
    String label,
    String evidenceId,
    String ref,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotActionOneOf.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotActionOneOf.copyWith.fieldName(...)`
class _$CopilotActionOneOfCWProxyImpl implements _$CopilotActionOneOfCWProxy {
  const _$CopilotActionOneOfCWProxyImpl(this._value);

  final CopilotActionOneOf _value;

  @override
  CopilotActionOneOf kind(CopilotActionOneOfKindEnum kind) => this(kind: kind);

  @override
  CopilotActionOneOf label(String label) => this(label: label);

  @override
  CopilotActionOneOf evidenceId(String evidenceId) =>
      this(evidenceId: evidenceId);

  @override
  CopilotActionOneOf ref(String ref) => this(ref: ref);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotActionOneOf(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotActionOneOf(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotActionOneOf call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? ref = const $CopyWithPlaceholder(),
  }) {
    return CopilotActionOneOf(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as CopilotActionOneOfKindEnum,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      ref: ref == const $CopyWithPlaceholder()
          ? _value.ref
          // ignore: cast_nullable_to_non_nullable
          : ref as String,
    );
  }
}

extension $CopilotActionOneOfCopyWith on CopilotActionOneOf {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotActionOneOf.copyWith(...)` or like so:`instanceOfCopilotActionOneOf.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotActionOneOfCWProxy get copyWith =>
      _$CopilotActionOneOfCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotActionOneOf _$CopilotActionOneOfFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CopilotActionOneOf', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['kind', 'label', 'evidenceId', 'ref'],
      );
      final val = CopilotActionOneOf(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$CopilotActionOneOfKindEnumEnumMap, v),
        ),
        label: $checkedConvert('label', (v) => v as String),
        evidenceId: $checkedConvert('evidenceId', (v) => v as String),
        ref: $checkedConvert('ref', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CopilotActionOneOfToJson(CopilotActionOneOf instance) =>
    <String, dynamic>{
      'kind': _$CopilotActionOneOfKindEnumEnumMap[instance.kind]!,
      'label': instance.label,
      'evidenceId': instance.evidenceId,
      'ref': instance.ref,
    };

const _$CopilotActionOneOfKindEnumEnumMap = {
  CopilotActionOneOfKindEnum.OPEN_EVIDENCE: 'OPEN_EVIDENCE',
};
