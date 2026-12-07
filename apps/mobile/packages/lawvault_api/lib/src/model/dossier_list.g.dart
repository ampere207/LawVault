// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierListCWProxy {
  DossierList items(List<Dossier> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierList(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierList call({List<Dossier> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossierList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossierList.copyWith.fieldName(...)`
class _$DossierListCWProxyImpl implements _$DossierListCWProxy {
  const _$DossierListCWProxyImpl(this._value);

  final DossierList _value;

  @override
  DossierList items(List<Dossier> items) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierList(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierList call({Object? items = const $CopyWithPlaceholder()}) {
    return DossierList(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Dossier>,
    );
  }
}

extension $DossierListCopyWith on DossierList {
  /// Returns a callable class that can be used as follows: `instanceOfDossierList.copyWith(...)` or like so:`instanceOfDossierList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierListCWProxy get copyWith => _$DossierListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DossierList _$DossierListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DossierList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = DossierList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Dossier.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DossierListToJson(DossierList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
