// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_dossier_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateDossierRequestCWProxy {
  CreateDossierRequest evidenceIds(List<String>? evidenceIds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateDossierRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateDossierRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateDossierRequest call({List<String>? evidenceIds});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateDossierRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateDossierRequest.copyWith.fieldName(...)`
class _$CreateDossierRequestCWProxyImpl
    implements _$CreateDossierRequestCWProxy {
  const _$CreateDossierRequestCWProxyImpl(this._value);

  final CreateDossierRequest _value;

  @override
  CreateDossierRequest evidenceIds(List<String>? evidenceIds) =>
      this(evidenceIds: evidenceIds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateDossierRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateDossierRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateDossierRequest call({
    Object? evidenceIds = const $CopyWithPlaceholder(),
  }) {
    return CreateDossierRequest(
      evidenceIds: evidenceIds == const $CopyWithPlaceholder()
          ? _value.evidenceIds
          // ignore: cast_nullable_to_non_nullable
          : evidenceIds as List<String>?,
    );
  }
}

extension $CreateDossierRequestCopyWith on CreateDossierRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateDossierRequest.copyWith(...)` or like so:`instanceOfCreateDossierRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateDossierRequestCWProxy get copyWith =>
      _$CreateDossierRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateDossierRequest _$CreateDossierRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateDossierRequest', json, ($checkedConvert) {
  final val = CreateDossierRequest(
    evidenceIds: $checkedConvert(
      'evidenceIds',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CreateDossierRequestToJson(
  CreateDossierRequest instance,
) => <String, dynamic>{'evidenceIds': ?instance.evidenceIds};
