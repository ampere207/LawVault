// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sec63_field.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$Sec63FieldCWProxy {
  Sec63Field key(String key);

  Sec63Field label(String label);

  Sec63Field type(Sec63FieldTypeEnum type);

  Sec63Field required_(bool required_);

  Sec63Field options(List<String>? options);

  Sec63Field requiredWhen(Map<String, String>? requiredWhen);

  Sec63Field suggested(Sec63FieldSuggested? suggested);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63Field(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63Field(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63Field call({
    String key,
    String label,
    Sec63FieldTypeEnum type,
    bool required_,
    List<String>? options,
    Map<String, String>? requiredWhen,
    Sec63FieldSuggested? suggested,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSec63Field.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSec63Field.copyWith.fieldName(...)`
class _$Sec63FieldCWProxyImpl implements _$Sec63FieldCWProxy {
  const _$Sec63FieldCWProxyImpl(this._value);

  final Sec63Field _value;

  @override
  Sec63Field key(String key) => this(key: key);

  @override
  Sec63Field label(String label) => this(label: label);

  @override
  Sec63Field type(Sec63FieldTypeEnum type) => this(type: type);

  @override
  Sec63Field required_(bool required_) => this(required_: required_);

  @override
  Sec63Field options(List<String>? options) => this(options: options);

  @override
  Sec63Field requiredWhen(Map<String, String>? requiredWhen) =>
      this(requiredWhen: requiredWhen);

  @override
  Sec63Field suggested(Sec63FieldSuggested? suggested) =>
      this(suggested: suggested);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63Field(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63Field(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63Field call({
    Object? key = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? required_ = const $CopyWithPlaceholder(),
    Object? options = const $CopyWithPlaceholder(),
    Object? requiredWhen = const $CopyWithPlaceholder(),
    Object? suggested = const $CopyWithPlaceholder(),
  }) {
    return Sec63Field(
      key: key == const $CopyWithPlaceholder()
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as Sec63FieldTypeEnum,
      required_: required_ == const $CopyWithPlaceholder()
          ? _value.required_
          // ignore: cast_nullable_to_non_nullable
          : required_ as bool,
      options: options == const $CopyWithPlaceholder()
          ? _value.options
          // ignore: cast_nullable_to_non_nullable
          : options as List<String>?,
      requiredWhen: requiredWhen == const $CopyWithPlaceholder()
          ? _value.requiredWhen
          // ignore: cast_nullable_to_non_nullable
          : requiredWhen as Map<String, String>?,
      suggested: suggested == const $CopyWithPlaceholder()
          ? _value.suggested
          // ignore: cast_nullable_to_non_nullable
          : suggested as Sec63FieldSuggested?,
    );
  }
}

extension $Sec63FieldCopyWith on Sec63Field {
  /// Returns a callable class that can be used as follows: `instanceOfSec63Field.copyWith(...)` or like so:`instanceOfSec63Field.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$Sec63FieldCWProxy get copyWith => _$Sec63FieldCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Sec63Field _$Sec63FieldFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Sec63Field', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'key',
          'label',
          'type',
          'required',
          'options',
          'requiredWhen',
          'suggested',
        ],
      );
      final val = Sec63Field(
        key: $checkedConvert('key', (v) => v as String),
        label: $checkedConvert('label', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$Sec63FieldTypeEnumEnumMap, v),
        ),
        required_: $checkedConvert('required', (v) => v as bool),
        options: $checkedConvert(
          'options',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        requiredWhen: $checkedConvert(
          'requiredWhen',
          (v) => (v as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as String),
          ),
        ),
        suggested: $checkedConvert(
          'suggested',
          (v) => v == null
              ? null
              : Sec63FieldSuggested.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    }, fieldKeyMap: const {'required_': 'required'});

Map<String, dynamic> _$Sec63FieldToJson(Sec63Field instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'type': _$Sec63FieldTypeEnumEnumMap[instance.type]!,
      'required': instance.required_,
      'options': instance.options,
      'requiredWhen': instance.requiredWhen,
      'suggested': instance.suggested?.toJson(),
    };

const _$Sec63FieldTypeEnumEnumMap = {
  Sec63FieldTypeEnum.text: 'text',
  Sec63FieldTypeEnum.multi: 'multi',
  Sec63FieldTypeEnum.date: 'date',
  Sec63FieldTypeEnum.time: 'time',
};
