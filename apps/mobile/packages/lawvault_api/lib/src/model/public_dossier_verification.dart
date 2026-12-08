//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/public_anchor_proof.dart';
import 'package:lawvault_api/src/model/public_dossier_verification_ledger.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_dossier_verification.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicDossierVerification {
  /// Returns a new [PublicDossierVerification] instance.
  PublicDossierVerification({
    required this.kind,

    required this.code,

    required this.generatedAt,

    required this.evidenceCount,

    required this.pdfSha256,

    required this.manifestSha256,

    required this.keyId,

    required this.signerCertSha256,

    required this.blockers,

    required this.warnings,

    required this.ledger,

    required this.anchor,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final PublicDossierVerificationKindEnum kind;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'generatedAt', required: true, includeIfNull: false)
  final DateTime generatedAt;

  @JsonKey(name: r'evidenceCount', required: true, includeIfNull: false)
  final int evidenceCount;

  @JsonKey(name: r'pdfSha256', required: true, includeIfNull: false)
  final String pdfSha256;

  @JsonKey(name: r'manifestSha256', required: true, includeIfNull: false)
  final String manifestSha256;

  @JsonKey(name: r'keyId', required: true, includeIfNull: false)
  final String keyId;

  @JsonKey(name: r'signerCertSha256', required: true, includeIfNull: false)
  final String signerCertSha256;

  @JsonKey(name: r'blockers', required: true, includeIfNull: false)
  final int blockers;

  @JsonKey(name: r'warnings', required: true, includeIfNull: false)
  final int warnings;

  @JsonKey(name: r'ledger', required: true, includeIfNull: false)
  final PublicDossierVerificationLedger ledger;

  /// Inclusion proof of the dossier registration in a public anchor batch; null until batched.
  @JsonKey(name: r'anchor', required: true, includeIfNull: true)
  final PublicAnchorProof? anchor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PublicDossierVerification &&
          other.kind == kind &&
          other.code == code &&
          other.generatedAt == generatedAt &&
          other.evidenceCount == evidenceCount &&
          other.pdfSha256 == pdfSha256 &&
          other.manifestSha256 == manifestSha256 &&
          other.keyId == keyId &&
          other.signerCertSha256 == signerCertSha256 &&
          other.blockers == blockers &&
          other.warnings == warnings &&
          other.ledger == ledger &&
          other.anchor == anchor;

  @override
  int get hashCode =>
      kind.hashCode +
      code.hashCode +
      generatedAt.hashCode +
      evidenceCount.hashCode +
      pdfSha256.hashCode +
      manifestSha256.hashCode +
      keyId.hashCode +
      signerCertSha256.hashCode +
      blockers.hashCode +
      warnings.hashCode +
      ledger.hashCode +
      (anchor == null ? 0 : anchor.hashCode);

  factory PublicDossierVerification.fromJson(Map<String, dynamic> json) =>
      _$PublicDossierVerificationFromJson(json);

  Map<String, dynamic> toJson() => _$PublicDossierVerificationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PublicDossierVerificationKindEnum {
  @JsonValue(r'DOSSIER')
  DOSSIER(r'DOSSIER');

  const PublicDossierVerificationKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
