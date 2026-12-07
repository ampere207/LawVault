// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_tsa.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierTsaCWProxy {
  DossierTsa name(String name);

  DossierTsa genTime(DateTime genTime);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierTsa(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierTsa(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierTsa call({String name, DateTime genTime});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossierTsa.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossierTsa.copyWith.fieldName(...)`
class _$DossierTsaCWProxyImpl implements _$DossierTsaCWProxy {
  const _$DossierTsaCWProxyImpl(this._value);

  final DossierTsa _value;

  @override
  DossierTsa name(String name) => this(name: name);

  @override
  DossierTsa genTime(DateTime genTime) => this(genTime: genTime);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierTsa(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierTsa(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierTsa call({
    Object? name = const $CopyWithPlaceholder(),
    Object? genTime = const $CopyWithPlaceholder(),
  }) {
    return DossierTsa(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      genTime: genTime == const $CopyWithPlaceholder()
          ? _value.genTime
          // ignore: cast_nullable_to_non_nullable
          : genTime as DateTime,
    );
  }
}

extension $DossierTsaCopyWith on DossierTsa {
  /// Returns a callable class that can be used as follows: `instanceOfDossierTsa.copyWith(...)` or like so:`instanceOfDossierTsa.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierTsaCWProxy get copyWith => _$DossierTsaCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DossierTsa _$DossierTsaFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DossierTsa', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'genTime']);
      final val = DossierTsa(
        name: $checkedConvert('name', (v) => v as String),
        genTime: $checkedConvert('genTime', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$DossierTsaToJson(DossierTsa instance) =>
    <String, dynamic>{
      'name': instance.name,
      'genTime': instance.genTime.toIso8601String(),
    };
