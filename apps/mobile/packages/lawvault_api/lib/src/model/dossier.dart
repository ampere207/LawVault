//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/dossier_status.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/dossier_tsa.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Dossier {
  /// Returns a new [Dossier] instance.
  Dossier({
    required this.id,

    required this.code,

    required this.caseId,

    required this.status,

    required this.evidenceCount,

    required this.ruleSet,

    required this.generator,

    required this.contentSha256,

    required this.pdfSha256,

    required this.pdfSize,

    required this.manifestSha256,

    required this.keyId,

    required this.signerCertSha256,

    required this.blockers,

    required this.warnings,

    required this.tsa,

    required this.registeredTxId,

    required this.registeredAt,

    required this.createdBy,

    required this.createdAt,

    required this.verifyUrl,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// LV-DOS-YYYY-NNNN
  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final DossierStatus status;

  @JsonKey(name: r'evidenceCount', required: true, includeIfNull: false)
  final int evidenceCount;

  @JsonKey(name: r'ruleSet', required: true, includeIfNull: false)
  final String ruleSet;

  @JsonKey(name: r'generator', required: true, includeIfNull: false)
  final String generator;

  /// SHA-256 of the JCS-canonical model the PDF was rendered from.
  @JsonKey(name: r'contentSha256', required: true, includeIfNull: false)
  final String contentSha256;

  @JsonKey(name: r'pdfSha256', required: true, includeIfNull: false)
  final String pdfSha256;

  @JsonKey(name: r'pdfSize', required: true, includeIfNull: false)
  final int pdfSize;

  /// SHA-256 of the JCS-canonical manifest (registered and signed).
  @JsonKey(name: r'manifestSha256', required: true, includeIfNull: false)
  final String manifestSha256;

  /// Ed25519 manifest-signing key id (see /public/keys).
  @JsonKey(name: r'keyId', required: true, includeIfNull: false)
  final String keyId;

  /// SHA-256 of the PAdES signing certificate (LawVault demo CA, not a CCA-licensed CA).
  @JsonKey(name: r'signerCertSha256', required: true, includeIfNull: false)
  final String signerCertSha256;

  @JsonKey(name: r'blockers', required: true, includeIfNull: false)
  final int blockers;

  @JsonKey(name: r'warnings', required: true, includeIfNull: false)
  final int warnings;

  @JsonKey(name: r'tsa', required: true, includeIfNull: true)
  final DossierTsa? tsa;

  @JsonKey(name: r'registeredTxId', required: true, includeIfNull: true)
  final String? registeredTxId;

  @JsonKey(name: r'registeredAt', required: true, includeIfNull: true)
  final DateTime? registeredAt;

  @JsonKey(name: r'createdBy', required: true, includeIfNull: true)
  final PersonRef? createdBy;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  /// Verify-portal link printed as the cover QR code.
  @JsonKey(name: r'verifyUrl', required: true, includeIfNull: false)
  final String verifyUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Dossier &&
          other.id == id &&
          other.code == code &&
          other.caseId == caseId &&
          other.status == status &&
          other.evidenceCount == evidenceCount &&
          other.ruleSet == ruleSet &&
          other.generator == generator &&
          other.contentSha256 == contentSha256 &&
          other.pdfSha256 == pdfSha256 &&
          other.pdfSize == pdfSize &&
          other.manifestSha256 == manifestSha256 &&
          other.keyId == keyId &&
          other.signerCertSha256 == signerCertSha256 &&
          other.blockers == blockers &&
          other.warnings == warnings &&
          other.tsa == tsa &&
          other.registeredTxId == registeredTxId &&
          other.registeredAt == registeredAt &&
          other.createdBy == createdBy &&
          other.createdAt == createdAt &&
          other.verifyUrl == verifyUrl;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      caseId.hashCode +
      status.hashCode +
      evidenceCount.hashCode +
      ruleSet.hashCode +
      generator.hashCode +
      contentSha256.hashCode +
      pdfSha256.hashCode +
      pdfSize.hashCode +
      manifestSha256.hashCode +
      keyId.hashCode +
      signerCertSha256.hashCode +
      blockers.hashCode +
      warnings.hashCode +
      (tsa == null ? 0 : tsa.hashCode) +
      (registeredTxId == null ? 0 : registeredTxId.hashCode) +
      (registeredAt == null ? 0 : registeredAt.hashCode) +
      (createdBy == null ? 0 : createdBy.hashCode) +
      createdAt.hashCode +
      verifyUrl.hashCode;

  factory Dossier.fromJson(Map<String, dynamic> json) =>
      _$DossierFromJson(json);

  Map<String, dynamic> toJson() => _$DossierToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
