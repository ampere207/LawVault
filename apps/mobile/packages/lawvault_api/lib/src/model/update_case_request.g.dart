// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_case_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateCaseRequestCWProxy {
  UpdateCaseRequest title(String? title);

  UpdateCaseRequest description(String? description);

  UpdateCaseRequest firNumber(String? firNumber);

  UpdateCaseRequest policeStation(String? policeStation);

  UpdateCaseRequest offenceSections(List<String>? offenceSections);

  UpdateCaseRequest status(CaseStatus? status);

  UpdateCaseRequest sensitivity(Sensitivity? sensitivity);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateCaseRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateCaseRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateCaseRequest call({
    String? title,
    String? description,
    String? firNumber,
    String? policeStation,
    List<String>? offenceSections,
    CaseStatus? status,
    Sensitivity? sensitivity,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateCaseRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateCaseRequest.copyWith.fieldName(...)`
class _$UpdateCaseRequestCWProxyImpl implements _$UpdateCaseRequestCWProxy {
  const _$UpdateCaseRequestCWProxyImpl(this._value);

  final UpdateCaseRequest _value;

  @override
  UpdateCaseRequest title(String? title) => this(title: title);

  @override
  UpdateCaseRequest description(String? description) =>
      this(description: description);

  @override
  UpdateCaseRequest firNumber(String? firNumber) => this(firNumber: firNumber);

  @override
  UpdateCaseRequest policeStation(String? policeStation) =>
      this(policeStation: policeStation);

  @override
  UpdateCaseRequest offenceSections(List<String>? offenceSections) =>
      this(offenceSections: offenceSections);

  @override
  UpdateCaseRequest status(CaseStatus? status) => this(status: status);

  @override
  UpdateCaseRequest sensitivity(Sensitivity? sensitivity) =>
      this(sensitivity: sensitivity);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateCaseRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateCaseRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateCaseRequest call({
    Object? title = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? firNumber = const $CopyWithPlaceholder(),
    Object? policeStation = const $CopyWithPlaceholder(),
    Object? offenceSections = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? sensitivity = const $CopyWithPlaceholder(),
  }) {
    return UpdateCaseRequest(
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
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
          : policeStation as String?,
      offenceSections: offenceSections == const $CopyWithPlaceholder()
          ? _value.offenceSections
          // ignore: cast_nullable_to_non_nullable
          : offenceSections as List<String>?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CaseStatus?,
      sensitivity: sensitivity == const $CopyWithPlaceholder()
          ? _value.sensitivity
          // ignore: cast_nullable_to_non_nullable
          : sensitivity as Sensitivity?,
    );
  }
}

extension $UpdateCaseRequestCopyWith on UpdateCaseRequest {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateCaseRequest.copyWith(...)` or like so:`instanceOfUpdateCaseRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateCaseRequestCWProxy get copyWith =>
      _$UpdateCaseRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateCaseRequest _$UpdateCaseRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateCaseRequest', json, ($checkedConvert) {
      final val = UpdateCaseRequest(
        title: $checkedConvert('title', (v) => v as String?),
        description: $checkedConvert('description', (v) => v as String?),
        firNumber: $checkedConvert('firNumber', (v) => v as String?),
        policeStation: $checkedConvert('policeStation', (v) => v as String?),
        offenceSections: $checkedConvert(
          'offenceSections',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecodeNullable(_$CaseStatusEnumMap, v),
        ),
        sensitivity: $checkedConvert(
          'sensitivity',
          (v) => $enumDecodeNullable(_$SensitivityEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UpdateCaseRequestToJson(UpdateCaseRequest instance) =>
    <String, dynamic>{
      'title': ?instance.title,
      'description': ?instance.description,
      'firNumber': ?instance.firNumber,
      'policeStation': ?instance.policeStation,
      'offenceSections': ?instance.offenceSections,
      'status': ?_$CaseStatusEnumMap[instance.status],
      'sensitivity': ?_$SensitivityEnumMap[instance.sensitivity],
    };

const _$CaseStatusEnumMap = {
  CaseStatus.OPEN: 'OPEN',
  CaseStatus.UNDER_INVESTIGATION: 'UNDER_INVESTIGATION',
  CaseStatus.CHARGESHEETED: 'CHARGESHEETED',
  CaseStatus.CLOSED: 'CLOSED',
  CaseStatus.ARCHIVED: 'ARCHIVED',
};

const _$SensitivityEnumMap = {
  Sensitivity.NORMAL: 'NORMAL',
  Sensitivity.RESTRICTED: 'RESTRICTED',
  Sensitivity.SEALED: 'SEALED',
};
