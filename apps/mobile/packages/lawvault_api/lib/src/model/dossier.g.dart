// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DossierCWProxy {
  Dossier id(String id);

  Dossier code(String code);

  Dossier caseId(String caseId);

  Dossier status(DossierStatus status);

  Dossier evidenceCount(int evidenceCount);

  Dossier ruleSet(String ruleSet);

  Dossier generator(String generator);

  Dossier contentSha256(String contentSha256);

  Dossier pdfSha256(String pdfSha256);

  Dossier pdfSize(int pdfSize);

  Dossier manifestSha256(String manifestSha256);

  Dossier keyId(String keyId);

  Dossier signerCertSha256(String signerCertSha256);

  Dossier blockers(int blockers);

  Dossier warnings(int warnings);

  Dossier tsa(DossierTsa? tsa);

  Dossier registeredTxId(String? registeredTxId);

  Dossier registeredAt(DateTime? registeredAt);

  Dossier createdBy(PersonRef? createdBy);

  Dossier createdAt(DateTime createdAt);

  Dossier verifyUrl(String verifyUrl);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Dossier(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Dossier(...).copyWith(id: 12, name: "My name")
  /// ````
  Dossier call({
    String id,
    String code,
    String caseId,
    DossierStatus status,
    int evidenceCount,
    String ruleSet,
    String generator,
    String contentSha256,
    String pdfSha256,
    int pdfSize,
    String manifestSha256,
    String keyId,
    String signerCertSha256,
    int blockers,
    int warnings,
    DossierTsa? tsa,
    String? registeredTxId,
    DateTime? registeredAt,
    PersonRef? createdBy,
    DateTime createdAt,
    String verifyUrl,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDossier.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDossier.copyWith.fieldName(...)`
class _$DossierCWProxyImpl implements _$DossierCWProxy {
  const _$DossierCWProxyImpl(this._value);

  final Dossier _value;

  @override
  Dossier id(String id) => this(id: id);

  @override
  Dossier code(String code) => this(code: code);

  @override
  Dossier caseId(String caseId) => this(caseId: caseId);

  @override
  Dossier status(DossierStatus status) => this(status: status);

  @override
  Dossier evidenceCount(int evidenceCount) =>
      this(evidenceCount: evidenceCount);

  @override
  Dossier ruleSet(String ruleSet) => this(ruleSet: ruleSet);

  @override
  Dossier generator(String generator) => this(generator: generator);

  @override
  Dossier contentSha256(String contentSha256) =>
      this(contentSha256: contentSha256);

  @override
  Dossier pdfSha256(String pdfSha256) => this(pdfSha256: pdfSha256);

  @override
  Dossier pdfSize(int pdfSize) => this(pdfSize: pdfSize);

  @override
  Dossier manifestSha256(String manifestSha256) =>
      this(manifestSha256: manifestSha256);

  @override
  Dossier keyId(String keyId) => this(keyId: keyId);

  @override
  Dossier signerCertSha256(String signerCertSha256) =>
      this(signerCertSha256: signerCertSha256);

  @override
  Dossier blockers(int blockers) => this(blockers: blockers);

  @override
  Dossier warnings(int warnings) => this(warnings: warnings);

  @override
  Dossier tsa(DossierTsa? tsa) => this(tsa: tsa);

  @override
  Dossier registeredTxId(String? registeredTxId) =>
      this(registeredTxId: registeredTxId);

  @override
  Dossier registeredAt(DateTime? registeredAt) =>
      this(registeredAt: registeredAt);

  @override
  Dossier createdBy(PersonRef? createdBy) => this(createdBy: createdBy);

  @override
  Dossier createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  Dossier verifyUrl(String verifyUrl) => this(verifyUrl: verifyUrl);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Dossier(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Dossier(...).copyWith(id: 12, name: "My name")
  /// ````
  Dossier call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? caseId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? evidenceCount = const $CopyWithPlaceholder(),
    Object? ruleSet = const $CopyWithPlaceholder(),
    Object? generator = const $CopyWithPlaceholder(),
    Object? contentSha256 = const $CopyWithPlaceholder(),
    Object? pdfSha256 = const $CopyWithPlaceholder(),
    Object? pdfSize = const $CopyWithPlaceholder(),
    Object? manifestSha256 = const $CopyWithPlaceholder(),
    Object? keyId = const $CopyWithPlaceholder(),
    Object? signerCertSha256 = const $CopyWithPlaceholder(),
    Object? blockers = const $CopyWithPlaceholder(),
    Object? warnings = const $CopyWithPlaceholder(),
    Object? tsa = const $CopyWithPlaceholder(),
    Object? registeredTxId = const $CopyWithPlaceholder(),
    Object? registeredAt = const $CopyWithPlaceholder(),
    Object? createdBy = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? verifyUrl = const $CopyWithPlaceholder(),
  }) {
    return Dossier(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as DossierStatus,
      evidenceCount: evidenceCount == const $CopyWithPlaceholder()
          ? _value.evidenceCount
          // ignore: cast_nullable_to_non_nullable
          : evidenceCount as int,
      ruleSet: ruleSet == const $CopyWithPlaceholder()
          ? _value.ruleSet
          // ignore: cast_nullable_to_non_nullable
          : ruleSet as String,
      generator: generator == const $CopyWithPlaceholder()
          ? _value.generator
          // ignore: cast_nullable_to_non_nullable
          : generator as String,
      contentSha256: contentSha256 == const $CopyWithPlaceholder()
          ? _value.contentSha256
          // ignore: cast_nullable_to_non_nullable
          : contentSha256 as String,
      pdfSha256: pdfSha256 == const $CopyWithPlaceholder()
          ? _value.pdfSha256
          // ignore: cast_nullable_to_non_nullable
          : pdfSha256 as String,
      pdfSize: pdfSize == const $CopyWithPlaceholder()
          ? _value.pdfSize
          // ignore: cast_nullable_to_non_nullable
          : pdfSize as int,
      manifestSha256: manifestSha256 == const $CopyWithPlaceholder()
          ? _value.manifestSha256
          // ignore: cast_nullable_to_non_nullable
          : manifestSha256 as String,
      keyId: keyId == const $CopyWithPlaceholder()
          ? _value.keyId
          // ignore: cast_nullable_to_non_nullable
          : keyId as String,
      signerCertSha256: signerCertSha256 == const $CopyWithPlaceholder()
          ? _value.signerCertSha256
          // ignore: cast_nullable_to_non_nullable
          : signerCertSha256 as String,
      blockers: blockers == const $CopyWithPlaceholder()
          ? _value.blockers
          // ignore: cast_nullable_to_non_nullable
          : blockers as int,
      warnings: warnings == const $CopyWithPlaceholder()
          ? _value.warnings
          // ignore: cast_nullable_to_non_nullable
          : warnings as int,
      tsa: tsa == const $CopyWithPlaceholder()
          ? _value.tsa
          // ignore: cast_nullable_to_non_nullable
          : tsa as DossierTsa?,
      registeredTxId: registeredTxId == const $CopyWithPlaceholder()
          ? _value.registeredTxId
          // ignore: cast_nullable_to_non_nullable
          : registeredTxId as String?,
      registeredAt: registeredAt == const $CopyWithPlaceholder()
          ? _value.registeredAt
          // ignore: cast_nullable_to_non_nullable
          : registeredAt as DateTime?,
      createdBy: createdBy == const $CopyWithPlaceholder()
          ? _value.createdBy
          // ignore: cast_nullable_to_non_nullable
          : createdBy as PersonRef?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      verifyUrl: verifyUrl == const $CopyWithPlaceholder()
          ? _value.verifyUrl
          // ignore: cast_nullable_to_non_nullable
          : verifyUrl as String,
    );
  }
}

extension $DossierCopyWith on Dossier {
  /// Returns a callable class that can be used as follows: `instanceOfDossier.copyWith(...)` or like so:`instanceOfDossier.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DossierCWProxy get copyWith => _$DossierCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Dossier _$DossierFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Dossier', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'code',
      'caseId',
      'status',
      'evidenceCount',
      'ruleSet',
      'generator',
      'contentSha256',
      'pdfSha256',
      'pdfSize',
      'manifestSha256',
      'keyId',
      'signerCertSha256',
      'blockers',
      'warnings',
      'tsa',
      'registeredTxId',
      'registeredAt',
      'createdBy',
      'createdAt',
      'verifyUrl',
    ],
  );
  final val = Dossier(
    id: $checkedConvert('id', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    caseId: $checkedConvert('caseId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$DossierStatusEnumMap, v),
    ),
    evidenceCount: $checkedConvert('evidenceCount', (v) => (v as num).toInt()),
    ruleSet: $checkedConvert('ruleSet', (v) => v as String),
    generator: $checkedConvert('generator', (v) => v as String),
    contentSha256: $checkedConvert('contentSha256', (v) => v as String),
    pdfSha256: $checkedConvert('pdfSha256', (v) => v as String),
    pdfSize: $checkedConvert('pdfSize', (v) => (v as num).toInt()),
    manifestSha256: $checkedConvert('manifestSha256', (v) => v as String),
    keyId: $checkedConvert('keyId', (v) => v as String),
    signerCertSha256: $checkedConvert('signerCertSha256', (v) => v as String),
    blockers: $checkedConvert('blockers', (v) => (v as num).toInt()),
    warnings: $checkedConvert('warnings', (v) => (v as num).toInt()),
    tsa: $checkedConvert(
      'tsa',
      (v) => v == null ? null : DossierTsa.fromJson(v as Map<String, dynamic>),
    ),
    registeredTxId: $checkedConvert('registeredTxId', (v) => v as String?),
    registeredAt: $checkedConvert(
      'registeredAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    createdBy: $checkedConvert(
      'createdBy',
      (v) => v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    verifyUrl: $checkedConvert('verifyUrl', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$DossierToJson(Dossier instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'caseId': instance.caseId,
  'status': _$DossierStatusEnumMap[instance.status]!,
  'evidenceCount': instance.evidenceCount,
  'ruleSet': instance.ruleSet,
  'generator': instance.generator,
  'contentSha256': instance.contentSha256,
  'pdfSha256': instance.pdfSha256,
  'pdfSize': instance.pdfSize,
  'manifestSha256': instance.manifestSha256,
  'keyId': instance.keyId,
  'signerCertSha256': instance.signerCertSha256,
  'blockers': instance.blockers,
  'warnings': instance.warnings,
  'tsa': instance.tsa?.toJson(),
  'registeredTxId': instance.registeredTxId,
  'registeredAt': instance.registeredAt?.toIso8601String(),
  'createdBy': instance.createdBy?.toJson(),
  'createdAt': instance.createdAt.toIso8601String(),
  'verifyUrl': instance.verifyUrl,
};

const _$DossierStatusEnumMap = {
  DossierStatus.REGISTERING: 'REGISTERING',
  DossierStatus.REGISTERED: 'REGISTERED',
  DossierStatus.FAILED: 'FAILED',
};
