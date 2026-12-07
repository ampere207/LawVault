// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_manifest.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierManifestCWProxy {
  DossierManifest format(DossierManifestFormatEnum format);

  DossierManifest dossierId(String dossierId);

  DossierManifest code(String code);

  DossierManifest caseCode(String caseCode);

  DossierManifest generatedAt(DateTime generatedAt);

  DossierManifest generator(String generator);

  DossierManifest ruleSet(String ruleSet);

  DossierManifest contentSha256(String contentSha256);

  DossierManifest pdfSha256(String pdfSha256);

  DossierManifest signerCertSha256(String signerCertSha256);

  DossierManifest tsa(DossierManifestTsa? tsa);

  DossierManifest items(List<DossierManifestItemsInner> items);

  DossierManifest warnings(List<DossierManifestWarningsInner> warnings);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifest(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifest call({
    DossierManifestFormatEnum format,
    String dossierId,
    String code,
    String caseCode,
    DateTime generatedAt,
    String generator,
    String ruleSet,
    String contentSha256,
    String pdfSha256,
    String signerCertSha256,
    DossierManifestTsa? tsa,
    List<DossierManifestItemsInner> items,
    List<DossierManifestWarningsInner> warnings,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossierManifest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossierManifest.copyWith.fieldName(...)`
class _$DossierManifestCWProxyImpl implements _$DossierManifestCWProxy {
  const _$DossierManifestCWProxyImpl(this._value);

  final DossierManifest _value;

  @override
  DossierManifest format(DossierManifestFormatEnum format) =>
      this(format: format);

  @override
  DossierManifest dossierId(String dossierId) => this(dossierId: dossierId);

  @override
  DossierManifest code(String code) => this(code: code);

  @override
  DossierManifest caseCode(String caseCode) => this(caseCode: caseCode);

  @override
  DossierManifest generatedAt(DateTime generatedAt) =>
      this(generatedAt: generatedAt);

  @override
  DossierManifest generator(String generator) => this(generator: generator);

  @override
  DossierManifest ruleSet(String ruleSet) => this(ruleSet: ruleSet);

  @override
  DossierManifest contentSha256(String contentSha256) =>
      this(contentSha256: contentSha256);

  @override
  DossierManifest pdfSha256(String pdfSha256) => this(pdfSha256: pdfSha256);

  @override
  DossierManifest signerCertSha256(String signerCertSha256) =>
      this(signerCertSha256: signerCertSha256);

  @override
  DossierManifest tsa(DossierManifestTsa? tsa) => this(tsa: tsa);

  @override
  DossierManifest items(List<DossierManifestItemsInner> items) =>
      this(items: items);

  @override
  DossierManifest warnings(List<DossierManifestWarningsInner> warnings) =>
      this(warnings: warnings);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DossierManifest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DossierManifest(...).copyWith(id: 12, name: "My name")
  /// ````
  DossierManifest call({
    Object? format = const $CopyWithPlaceholder(),
    Object? dossierId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? caseCode = const $CopyWithPlaceholder(),
    Object? generatedAt = const $CopyWithPlaceholder(),
    Object? generator = const $CopyWithPlaceholder(),
    Object? ruleSet = const $CopyWithPlaceholder(),
    Object? contentSha256 = const $CopyWithPlaceholder(),
    Object? pdfSha256 = const $CopyWithPlaceholder(),
    Object? signerCertSha256 = const $CopyWithPlaceholder(),
    Object? tsa = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? warnings = const $CopyWithPlaceholder(),
  }) {
    return DossierManifest(
      format: format == const $CopyWithPlaceholder()
          ? _value.format
          // ignore: cast_nullable_to_non_nullable
          : format as DossierManifestFormatEnum,
      dossierId: dossierId == const $CopyWithPlaceholder()
          ? _value.dossierId
          // ignore: cast_nullable_to_non_nullable
          : dossierId as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      caseCode: caseCode == const $CopyWithPlaceholder()
          ? _value.caseCode
          // ignore: cast_nullable_to_non_nullable
          : caseCode as String,
      generatedAt: generatedAt == const $CopyWithPlaceholder()
          ? _value.generatedAt
          // ignore: cast_nullable_to_non_nullable
          : generatedAt as DateTime,
      generator: generator == const $CopyWithPlaceholder()
          ? _value.generator
          // ignore: cast_nullable_to_non_nullable
          : generator as String,
      ruleSet: ruleSet == const $CopyWithPlaceholder()
          ? _value.ruleSet
          // ignore: cast_nullable_to_non_nullable
          : ruleSet as String,
      contentSha256: contentSha256 == const $CopyWithPlaceholder()
          ? _value.contentSha256
          // ignore: cast_nullable_to_non_nullable
          : contentSha256 as String,
      pdfSha256: pdfSha256 == const $CopyWithPlaceholder()
          ? _value.pdfSha256
          // ignore: cast_nullable_to_non_nullable
          : pdfSha256 as String,
      signerCertSha256: signerCertSha256 == const $CopyWithPlaceholder()
          ? _value.signerCertSha256
          // ignore: cast_nullable_to_non_nullable
          : signerCertSha256 as String,
      tsa: tsa == const $CopyWithPlaceholder()
          ? _value.tsa
          // ignore: cast_nullable_to_non_nullable
          : tsa as DossierManifestTsa?,
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<DossierManifestItemsInner>,
      warnings: warnings == const $CopyWithPlaceholder()
          ? _value.warnings
          // ignore: cast_nullable_to_non_nullable
          : warnings as List<DossierManifestWarningsInner>,
    );
  }
}

extension $DossierManifestCopyWith on DossierManifest {
  /// Returns a callable class that can be used as follows: `instanceOfDossierManifest.copyWith(...)` or like so:`instanceOfDossierManifest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierManifestCWProxy get copyWith => _$DossierManifestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DossierManifest _$DossierManifestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DossierManifest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'format',
      'dossierId',
      'code',
      'caseCode',
      'generatedAt',
      'generator',
      'ruleSet',
      'contentSha256',
      'pdfSha256',
      'signerCertSha256',
      'tsa',
      'items',
      'warnings',
    ],
  );
  final val = DossierManifest(
    format: $checkedConvert(
      'format',
      (v) => $enumDecode(_$DossierManifestFormatEnumEnumMap, v),
    ),
    dossierId: $checkedConvert('dossierId', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    caseCode: $checkedConvert('caseCode', (v) => v as String),
    generatedAt: $checkedConvert(
      'generatedAt',
      (v) => DateTime.parse(v as String),
    ),
    generator: $checkedConvert('generator', (v) => v as String),
    ruleSet: $checkedConvert('ruleSet', (v) => v as String),
    contentSha256: $checkedConvert('contentSha256', (v) => v as String),
    pdfSha256: $checkedConvert('pdfSha256', (v) => v as String),
    signerCertSha256: $checkedConvert('signerCertSha256', (v) => v as String),
    tsa: $checkedConvert(
      'tsa',
      (v) => v == null
          ? null
          : DossierManifestTsa.fromJson(v as Map<String, dynamic>),
    ),
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                DossierManifestItemsInner.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    warnings: $checkedConvert(
      'warnings',
      (v) => (v as List<dynamic>)
          .map(
            (e) => DossierManifestWarningsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$DossierManifestToJson(DossierManifest instance) =>
    <String, dynamic>{
      'format': _$DossierManifestFormatEnumEnumMap[instance.format]!,
      'dossierId': instance.dossierId,
      'code': instance.code,
      'caseCode': instance.caseCode,
      'generatedAt': instance.generatedAt.toIso8601String(),
      'generator': instance.generator,
      'ruleSet': instance.ruleSet,
      'contentSha256': instance.contentSha256,
      'pdfSha256': instance.pdfSha256,
      'signerCertSha256': instance.signerCertSha256,
      'tsa': instance.tsa?.toJson(),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'warnings': instance.warnings.map((e) => e.toJson()).toList(),
    };

const _$DossierManifestFormatEnumEnumMap = {
  DossierManifestFormatEnum.lawvaultDossierManifestSlash1:
      'lawvault-dossier-manifest/1',
};
