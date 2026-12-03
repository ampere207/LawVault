// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_case_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateCaseRequestCWProxy {
  CreateCaseRequest title(String title);

  CreateCaseRequest description(String? description);

  CreateCaseRequest firNumber(String? firNumber);

  CreateCaseRequest policeStation(String policeStation);

  CreateCaseRequest offenceSections(List<String>? offenceSections);

  CreateCaseRequest sensitivity(Sensitivity? sensitivity);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCaseRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCaseRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCaseRequest call({
    String title,
    String? description,
    String? firNumber,
    String policeStation,
    List<String>? offenceSections,
    Sensitivity? sensitivity,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateCaseRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateCaseRequest.copyWith.fieldName(...)`
class _$CreateCaseRequestCWProxyImpl implements _$CreateCaseRequestCWProxy {
  const _$CreateCaseRequestCWProxyImpl(this._value);

  final CreateCaseRequest _value;

  @override
  CreateCaseRequest title(String title) => this(title: title);

  @override
  CreateCaseRequest description(String? description) =>
      this(description: description);

  @override
  CreateCaseRequest firNumber(String? firNumber) => this(firNumber: firNumber);

  @override
  CreateCaseRequest policeStation(String policeStation) =>
      this(policeStation: policeStation);

  @override
  CreateCaseRequest offenceSections(List<String>? offenceSections) =>
      this(offenceSections: offenceSections);

  @override
  CreateCaseRequest sensitivity(Sensitivity? sensitivity) =>
      this(sensitivity: sensitivity);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCaseRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCaseRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCaseRequest call({
    Object? title = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? firNumber = const $CopyWithPlaceholder(),
    Object? policeStation = const $CopyWithPlaceholder(),
    Object? offenceSections = const $CopyWithPlaceholder(),
    Object? sensitivity = const $CopyWithPlaceholder(),
  }) {
    return CreateCaseRequest(
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      firNumber: firNumber == const $CopyWithPlaceholder()
          ? _value.firNumber
          // ignore: cast_nullable_to_non_nullable
          : firNumber as String?,
      policeStation: policeStation == const $CopyWithPlaceholder()
          ? _value.policeStation
          // ignore: cast_nullable_to_non_nullable
          : policeStation as String,
      offenceSections: offenceSections == const $CopyWithPlaceholder()
          ? _value.offenceSections
          // ignore: cast_nullable_to_non_nullable
          : offenceSections as List<String>?,
      sensitivity: sensitivity == const $CopyWithPlaceholder()
          ? _value.sensitivity
          // ignore: cast_nullable_to_non_nullable
          : sensitivity as Sensitivity?,
    );
  }
}

extension $CreateCaseRequestCopyWith on CreateCaseRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateCaseRequest.copyWith(...)` or like so:`instanceOfCreateCaseRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateCaseRequestCWProxy get copyWith =>
      _$CreateCaseRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateCaseRequest _$CreateCaseRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateCaseRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['title', 'policeStation']);
      final val = CreateCaseRequest(
        title: $checkedConvert('title', (v) => v as String),
        description: $checkedConvert('description', (v) => v as String?),
        firNumber: $checkedConvert('firNumber', (v) => v as String?),
        policeStation: $checkedConvert('policeStation', (v) => v as String),
        offenceSections: $checkedConvert(
          'offenceSections',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        sensitivity: $checkedConvert(
          'sensitivity',
          (v) =>
              $enumDecodeNullable(_$SensitivityEnumMap, v) ??
              Sensitivity.NORMAL,
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateCaseRequestToJson(CreateCaseRequest instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': ?instance.description,
      'firNumber': ?instance.firNumber,
      'policeStation': instance.policeStation,
      'offenceSections': ?instance.offenceSections,
      'sensitivity': ?_$SensitivityEnumMap[instance.sensitivity],
    };

const _$SensitivityEnumMap = {
  Sensitivity.NORMAL: 'NORMAL',
  Sensitivity.RESTRICTED: 'RESTRICTED',
  Sensitivity.SEALED: 'SEALED',
};
