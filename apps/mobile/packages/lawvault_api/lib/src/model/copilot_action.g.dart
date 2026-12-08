// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_action.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotActionCWProxy {
  CopilotAction kind(CopilotActionKindEnum kind);

  CopilotAction label(String label);

  CopilotAction evidenceId(String evidenceId);

  CopilotAction ref(String ref);

  CopilotAction correlationId(String correlationId);

  CopilotAction title(String title);

  CopilotAction instructions(String? instructions);

  CopilotAction lat(num? lat);

  CopilotAction lon(num? lon);

  CopilotAction basedOn(String? basedOn);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotAction(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotAction(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotAction call({
    CopilotActionKindEnum kind,
    String label,
    String evidenceId,
    String ref,
    String correlationId,
    String title,
    String? instructions,
    num? lat,
    num? lon,
    String? basedOn,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotAction.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotAction.copyWith.fieldName(...)`
class _$CopilotActionCWProxyImpl implements _$CopilotActionCWProxy {
  const _$CopilotActionCWProxyImpl(this._value);

  final CopilotAction _value;

  @override
  CopilotAction kind(CopilotActionKindEnum kind) => this(kind: kind);

  @override
  CopilotAction label(String label) => this(label: label);

  @override
  CopilotAction evidenceId(String evidenceId) => this(evidenceId: evidenceId);

  @override
  CopilotAction ref(String ref) => this(ref: ref);

  @override
  CopilotAction correlationId(String correlationId) =>
      this(correlationId: correlationId);

  @override
  CopilotAction title(String title) => this(title: title);

  @override
  CopilotAction instructions(String? instructions) =>
      this(instructions: instructions);

  @override
  CopilotAction lat(num? lat) => this(lat: lat);

  @override
  CopilotAction lon(num? lon) => this(lon: lon);

  @override
  CopilotAction basedOn(String? basedOn) => this(basedOn: basedOn);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotAction(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotAction(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotAction call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? ref = const $CopyWithPlaceholder(),
    Object? correlationId = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? instructions = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? basedOn = const $CopyWithPlaceholder(),
  }) {
    return CopilotAction(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as CopilotActionKindEnum,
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
      correlationId: correlationId == const $CopyWithPlaceholder()
          ? _value.correlationId
          // ignore: cast_nullable_to_non_nullable
          : correlationId as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      instructions: instructions == const $CopyWithPlaceholder()
          ? _value.instructions
          // ignore: cast_nullable_to_non_nullable
          : instructions as String?,
      lat: lat == const $CopyWithPlaceholder()
          ? _value.lat
          // ignore: cast_nullable_to_non_nullable
          : lat as num?,
      lon: lon == const $CopyWithPlaceholder()
          ? _value.lon
          // ignore: cast_nullable_to_non_nullable
          : lon as num?,
      basedOn: basedOn == const $CopyWithPlaceholder()
          ? _value.basedOn
          // ignore: cast_nullable_to_non_nullable
          : basedOn as String?,
    );
  }
}

extension $CopilotActionCopyWith on CopilotAction {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotAction.copyWith(...)` or like so:`instanceOfCopilotAction.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotActionCWProxy get copyWith => _$CopilotActionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotAction _$CopilotActionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CopilotAction', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'kind',
          'label',
          'evidenceId',
          'ref',
          'correlationId',
          'title',
          'instructions',
          'lat',
          'lon',
          'basedOn',
        ],
      );
      final val = CopilotAction(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$CopilotActionKindEnumEnumMap, v),
        ),
        label: $checkedConvert('label', (v) => v as String),
        evidenceId: $checkedConvert('evidenceId', (v) => v as String),
        ref: $checkedConvert('ref', (v) => v as String),
        correlationId: $checkedConvert('correlationId', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        instructions: $checkedConvert('instructions', (v) => v as String?),
        lat: $checkedConvert('lat', (v) => v as num?),
        lon: $checkedConvert('lon', (v) => v as num?),
        basedOn: $checkedConvert('basedOn', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CopilotActionToJson(CopilotAction instance) =>
    <String, dynamic>{
      'kind': _$CopilotActionKindEnumEnumMap[instance.kind]!,
      'label': instance.label,
      'evidenceId': instance.evidenceId,
      'ref': instance.ref,
      'correlationId': instance.correlationId,
      'title': instance.title,
      'instructions': instance.instructions,
      'lat': instance.lat,
      'lon': instance.lon,
      'basedOn': instance.basedOn,
    };

const _$CopilotActionKindEnumEnumMap = {
  CopilotActionKindEnum.CREATE_TASK: 'CREATE_TASK',
};
