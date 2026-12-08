// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'copilot_action_one_of2.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CopilotActionOneOf2CWProxy {
  CopilotActionOneOf2 kind(CopilotActionOneOf2KindEnum kind);

  CopilotActionOneOf2 label(String label);

  CopilotActionOneOf2 title(String title);

  CopilotActionOneOf2 instructions(String? instructions);

  CopilotActionOneOf2 lat(num? lat);

  CopilotActionOneOf2 lon(num? lon);

  CopilotActionOneOf2 basedOn(String? basedOn);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotActionOneOf2(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotActionOneOf2(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotActionOneOf2 call({
    CopilotActionOneOf2KindEnum kind,
    String label,
    String title,
    String? instructions,
    num? lat,
    num? lon,
    String? basedOn,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCopilotActionOneOf2.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCopilotActionOneOf2.copyWith.fieldName(...)`
class _$CopilotActionOneOf2CWProxyImpl implements _$CopilotActionOneOf2CWProxy {
  const _$CopilotActionOneOf2CWProxyImpl(this._value);

  final CopilotActionOneOf2 _value;

  @override
  CopilotActionOneOf2 kind(CopilotActionOneOf2KindEnum kind) =>
      this(kind: kind);

  @override
  CopilotActionOneOf2 label(String label) => this(label: label);

  @override
  CopilotActionOneOf2 title(String title) => this(title: title);

  @override
  CopilotActionOneOf2 instructions(String? instructions) =>
      this(instructions: instructions);

  @override
  CopilotActionOneOf2 lat(num? lat) => this(lat: lat);

  @override
  CopilotActionOneOf2 lon(num? lon) => this(lon: lon);

  @override
  CopilotActionOneOf2 basedOn(String? basedOn) => this(basedOn: basedOn);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CopilotActionOneOf2(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CopilotActionOneOf2(...).copyWith(id: 12, name: "My name")
  /// ````
  CopilotActionOneOf2 call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? instructions = const $CopyWithPlaceholder(),
    Object? lat = const $CopyWithPlaceholder(),
    Object? lon = const $CopyWithPlaceholder(),
    Object? basedOn = const $CopyWithPlaceholder(),
  }) {
    return CopilotActionOneOf2(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as CopilotActionOneOf2KindEnum,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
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

extension $CopilotActionOneOf2CopyWith on CopilotActionOneOf2 {
  /// Returns a callable class that can be used as follows: `instanceOfCopilotActionOneOf2.copyWith(...)` or like so:`instanceOfCopilotActionOneOf2.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CopilotActionOneOf2CWProxy get copyWith =>
      _$CopilotActionOneOf2CWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CopilotActionOneOf2 _$CopilotActionOneOf2FromJson(Map<String, dynamic> json) =>
    $checkedCreate('CopilotActionOneOf2', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'kind',
          'label',
          'title',
          'instructions',
          'lat',
          'lon',
          'basedOn',
        ],
      );
      final val = CopilotActionOneOf2(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$CopilotActionOneOf2KindEnumEnumMap, v),
        ),
        label: $checkedConvert('label', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        instructions: $checkedConvert('instructions', (v) => v as String?),
        lat: $checkedConvert('lat', (v) => v as num?),
        lon: $checkedConvert('lon', (v) => v as num?),
        basedOn: $checkedConvert('basedOn', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CopilotActionOneOf2ToJson(
  CopilotActionOneOf2 instance,
) => <String, dynamic>{
  'kind': _$CopilotActionOneOf2KindEnumEnumMap[instance.kind]!,
  'label': instance.label,
  'title': instance.title,
  'instructions': instance.instructions,
  'lat': instance.lat,
  'lon': instance.lon,
  'basedOn': instance.basedOn,
};

const _$CopilotActionOneOf2KindEnumEnumMap = {
  CopilotActionOneOf2KindEnum.CREATE_TASK: 'CREATE_TASK',
};
