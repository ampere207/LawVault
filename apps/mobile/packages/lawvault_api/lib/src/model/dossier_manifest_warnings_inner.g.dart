// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_manifest_warnings_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierManifestWarningsInnerCWProxy {
  DossierManifestWarningsInner rule(String rule);

  DossierManifestWarningsInner severity(
    DossierManifestWarningsInnerSeverityEnum severity,
  );

  DossierManifestWarningsInner evidenceIds(List<String> evidenceIds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestWarningsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestWarningsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestWarningsInner call({
    String rule,
    DossierManifestWarningsInnerSeverityEnum severity,
    List<String> evidenceIds,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossierManifestWarningsInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossierManifestWarningsInner.copyWith.fieldName(...)`
class _$DossierManifestWarningsInnerCWProxyImpl
    implements _$DossierManifestWarningsInnerCWProxy {
  const _$DossierManifestWarningsInnerCWProxyImpl(this._value);

  final DossierManifestWarningsInner _value;

  @override
  DossierManifestWarningsInner rule(String rule) => this(rule: rule);

  @override
  DossierManifestWarningsInner severity(
    DossierManifestWarningsInnerSeverityEnum severity,
  ) => this(severity: severity);

  @override
  DossierManifestWarningsInner evidenceIds(List<String> evidenceIds) =>
      this(evidenceIds: evidenceIds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifestWarningsInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifestWarningsInner(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifestWarningsInner call({
    Object? rule = const $CopyWithPlaceholder(),
    Object? severity = const $CopyWithPlaceholder(),
    Object? evidenceIds = const $CopyWithPlaceholder(),
  }) {
    return DossierManifestWarningsInner(
      rule: rule == const $CopyWithPlaceholder()
          ? _value.rule
          // ignore: cast_nullable_to_non_nullable
          : rule as String,
      severity: severity == const $CopyWithPlaceholder()
          ? _value.severity
          // ignore: cast_nullable_to_non_nullable
          : severity as DossierManifestWarningsInnerSeverityEnum,
      evidenceIds: evidenceIds == const $CopyWithPlaceholder()
          ? _value.evidenceIds
          // ignore: cast_nullable_to_non_nullable
          : evidenceIds as List<String>,
    );
  }
}

extension $DossierManifestWarningsInnerCopyWith
    on DossierManifestWarningsInner {
  /// Returns a callable class that can be used as follows: `instanceOfDossierManifestWarningsInner.copyWith(...)` or like so:`instanceOfDossierManifestWarningsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierManifestWarningsInnerCWProxy get copyWith =>
      _$DossierManifestWarningsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DossierManifestWarningsInner _$DossierManifestWarningsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DossierManifestWarningsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['rule', 'severity', 'evidenceIds']);
  final val = DossierManifestWarningsInner(
    rule: $checkedConvert('rule', (v) => v as String),
    severity: $checkedConvert(
      'severity',
      (v) => $enumDecode(_$DossierManifestWarningsInnerSeverityEnumEnumMap, v),
    ),
    evidenceIds: $checkedConvert(
      'evidenceIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$DossierManifestWarningsInnerToJson(
  DossierManifestWarningsInner instance,
) => <String, dynamic>{
  'rule': instance.rule,
  'severity':
      _$DossierManifestWarningsInnerSeverityEnumEnumMap[instance.severity]!,
  'evidenceIds': instance.evidenceIds,
};

const _$DossierManifestWarningsInnerSeverityEnumEnumMap = {
  DossierManifestWarningsInnerSeverityEnum.INFO: 'INFO',
  DossierManifestWarningsInnerSeverityEnum.WARN: 'WARN',
  DossierManifestWarningsInnerSeverityEnum.BLOCKER: 'BLOCKER',
};
