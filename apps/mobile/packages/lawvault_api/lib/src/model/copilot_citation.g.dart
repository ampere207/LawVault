// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_citation.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotCitationCWProxy {
  CopilotCitation ref(String ref);

  CopilotCitation kind(CopilotCitationKindEnum kind);

  CopilotCitation targetId(String? targetId);

  CopilotCitation label(String label);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotCitation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotCitation(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotCitation call({
    String ref,
    CopilotCitationKindEnum kind,
    String? targetId,
    String label,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotCitation.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotCitation.copyWith.fieldName(...)`
class _$CopilotCitationCWProxyImpl implements _$CopilotCitationCWProxy {
  const _$CopilotCitationCWProxyImpl(this._value);

  final CopilotCitation _value;

  @override
  CopilotCitation ref(String ref) => this(ref: ref);

  @override
  CopilotCitation kind(CopilotCitationKindEnum kind) => this(kind: kind);

  @override
  CopilotCitation targetId(String? targetId) => this(targetId: targetId);

  @override
  CopilotCitation label(String label) => this(label: label);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotCitation(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotCitation(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotCitation call({
    Object? ref = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? targetId = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
  }) {
    return CopilotCitation(
      ref: ref == const $CopyWithPlaceholder()
          ? _value.ref
          // ignore: cast_nullable_to_non_nullable
          : ref as String,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as CopilotCitationKindEnum,
      targetId: targetId == const $CopyWithPlaceholder()
          ? _value.targetId
          // ignore: cast_nullable_to_non_nullable
          : targetId as String?,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
    );
  }
}

extension $CopilotCitationCopyWith on CopilotCitation {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotCitation.copyWith(...)` or like so:`instanceOfCopilotCitation.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotCitationCWProxy get copyWith => _$CopilotCitationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotCitation _$CopilotCitationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CopilotCitation', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['ref', 'kind', 'targetId', 'label'],
      );
      final val = CopilotCitation(
        ref: $checkedConvert('ref', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$CopilotCitationKindEnumEnumMap, v),
        ),
        targetId: $checkedConvert('targetId', (v) => v as String?),
        label: $checkedConvert('label', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CopilotCitationToJson(CopilotCitation instance) =>
    <String, dynamic>{
      'ref': instance.ref,
      'kind': _$CopilotCitationKindEnumEnumMap[instance.kind]!,
      'targetId': instance.targetId,
      'label': instance.label,
    };

const _$CopilotCitationKindEnumEnumMap = {
  CopilotCitationKindEnum.CASE: 'CASE',
  CopilotCitationKindEnum.EVIDENCE: 'EVIDENCE',
  CopilotCitationKindEnum.TASK: 'TASK',
  CopilotCitationKindEnum.CORRELATION: 'CORRELATION',
  CopilotCitationKindEnum.LEGAL: 'LEGAL',
};
