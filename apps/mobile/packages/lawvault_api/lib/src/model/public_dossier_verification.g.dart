// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_dossier_verification.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicDossierVerificationCWProxy {
  PublicDossierVerification kind(PublicDossierVerificationKindEnum kind);

  PublicDossierVerification code(String code);

  PublicDossierVerification generatedAt(DateTime generatedAt);

  PublicDossierVerification evidenceCount(int evidenceCount);

  PublicDossierVerification pdfSha256(String pdfSha256);

  PublicDossierVerification manifestSha256(String manifestSha256);

  PublicDossierVerification keyId(String keyId);

  PublicDossierVerification signerCertSha256(String signerCertSha256);

  PublicDossierVerification blockers(int blockers);

  PublicDossierVerification warnings(int warnings);

  PublicDossierVerification ledger(PublicDossierVerificationLedger ledger);

  PublicDossierVerification anchor(PublicAnchorProof? anchor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicDossierVerification(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicDossierVerification(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicDossierVerification call({
    PublicDossierVerificationKindEnum kind,
    String code,
    DateTime generatedAt,
    int evidenceCount,
    String pdfSha256,
    String manifestSha256,
    String keyId,
    String signerCertSha256,
    int blockers,
    int warnings,
    PublicDossierVerificationLedger ledger,
    PublicAnchorProof? anchor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicDossierVerification.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicDossierVerification.copyWith.fieldName(...)`
class _$PublicDossierVerificationCWProxyImpl
    implements _$PublicDossierVerificationCWProxy {
  const _$PublicDossierVerificationCWProxyImpl(this._value);

  final PublicDossierVerification _value;

  @override
  PublicDossierVerification kind(PublicDossierVerificationKindEnum kind) =>
      this(kind: kind);

  @override
  PublicDossierVerification code(String code) => this(code: code);

  @override
  PublicDossierVerification generatedAt(DateTime generatedAt) =>
      this(generatedAt: generatedAt);

  @override
  PublicDossierVerification evidenceCount(int evidenceCount) =>
      this(evidenceCount: evidenceCount);

  @override
  PublicDossierVerification pdfSha256(String pdfSha256) =>
      this(pdfSha256: pdfSha256);

  @override
  PublicDossierVerification manifestSha256(String manifestSha256) =>
      this(manifestSha256: manifestSha256);

  @override
  PublicDossierVerification keyId(String keyId) => this(keyId: keyId);

  @override
  PublicDossierVerification signerCertSha256(String signerCertSha256) =>
      this(signerCertSha256: signerCertSha256);

  @override
  PublicDossierVerification blockers(int blockers) => this(blockers: blockers);

  @override
  PublicDossierVerification warnings(int warnings) => this(warnings: warnings);

  @override
  PublicDossierVerification ledger(PublicDossierVerificationLedger ledger) =>
      this(ledger: ledger);

  @override
  PublicDossierVerification anchor(PublicAnchorProof? anchor) =>
      this(anchor: anchor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicDossierVerification(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicDossierVerification(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicDossierVerification call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? generatedAt = const $CopyWithPlaceholder(),
    Object? evidenceCount = const $CopyWithPlaceholder(),
    Object? pdfSha256 = const $CopyWithPlaceholder(),
    Object? manifestSha256 = const $CopyWithPlaceholder(),
    Object? keyId = const $CopyWithPlaceholder(),
    Object? signerCertSha256 = const $CopyWithPlaceholder(),
    Object? blockers = const $CopyWithPlaceholder(),
    Object? warnings = const $CopyWithPlaceholder(),
    Object? ledger = const $CopyWithPlaceholder(),
    Object? anchor = const $CopyWithPlaceholder(),
  }) {
    return PublicDossierVerification(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as PublicDossierVerificationKindEnum,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      generatedAt: generatedAt == const $CopyWithPlaceholder()
          ? _value.generatedAt
          // ignore: cast_nullable_to_non_nullable
          : generatedAt as DateTime,
      evidenceCount: evidenceCount == const $CopyWithPlaceholder()
          ? _value.evidenceCount
          // ignore: cast_nullable_to_non_nullable
          : evidenceCount as int,
      pdfSha256: pdfSha256 == const $CopyWithPlaceholder()
          ? _value.pdfSha256
          // ignore: cast_nullable_to_non_nullable
          : pdfSha256 as String,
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
      ledger: ledger == const $CopyWithPlaceholder()
          ? _value.ledger
          // ignore: cast_nullable_to_non_nullable
          : ledger as PublicDossierVerificationLedger,
      anchor: anchor == const $CopyWithPlaceholder()
          ? _value.anchor
          // ignore: cast_nullable_to_non_nullable
          : anchor as PublicAnchorProof?,
    );
  }
}

extension $PublicDossierVerificationCopyWith on PublicDossierVerification {
  /// Returns a callable class that can be used as follows: `instanceOfPublicDossierVerification.copyWith(...)` or like so:`instanceOfPublicDossierVerification.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicDossierVerificationCWProxy get copyWith =>
      _$PublicDossierVerificationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicDossierVerification _$PublicDossierVerificationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicDossierVerification', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'kind',
      'code',
      'generatedAt',
      'evidenceCount',
      'pdfSha256',
      'manifestSha256',
      'keyId',
      'signerCertSha256',
      'blockers',
      'warnings',
      'ledger',
      'anchor',
    ],
  );
  final val = PublicDossierVerification(
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(_$PublicDossierVerificationKindEnumEnumMap, v),
    ),
    code: $checkedConvert('code', (v) => v as String),
    generatedAt: $checkedConvert(
      'generatedAt',
      (v) => DateTime.parse(v as String),
    ),
    evidenceCount: $checkedConvert('evidenceCount', (v) => (v as num).toInt()),
    pdfSha256: $checkedConvert('pdfSha256', (v) => v as String),
    manifestSha256: $checkedConvert('manifestSha256', (v) => v as String),
    keyId: $checkedConvert('keyId', (v) => v as String),
    signerCertSha256: $checkedConvert('signerCertSha256', (v) => v as String),
    blockers: $checkedConvert('blockers', (v) => (v as num).toInt()),
    warnings: $checkedConvert('warnings', (v) => (v as num).toInt()),
    ledger: $checkedConvert(
      'ledger',
      (v) =>
          PublicDossierVerificationLedger.fromJson(v as Map<String, dynamic>),
    ),
    anchor: $checkedConvert(
      'anchor',
      (v) => v == null
          ? null
          : PublicAnchorProof.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicDossierVerificationToJson(
  PublicDossierVerification instance,
) => <String, dynamic>{
  'kind': _$PublicDossierVerificationKindEnumEnumMap[instance.kind]!,
  'code': instance.code,
  'generatedAt': instance.generatedAt.toIso8601String(),
  'evidenceCount': instance.evidenceCount,
  'pdfSha256': instance.pdfSha256,
  'manifestSha256': instance.manifestSha256,
  'keyId': instance.keyId,
  'signerCertSha256': instance.signerCertSha256,
  'blockers': instance.blockers,
  'warnings': instance.warnings,
  'ledger': instance.ledger.toJson(),
  'anchor': instance.anchor?.toJson(),
};

const _$PublicDossierVerificationKindEnumEnumMap = {
  PublicDossierVerificationKindEnum.DOSSIER: 'DOSSIER',
};
