//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/public_verification_last_integrity_check.dart';
import 'package:lawvault_api/src/model/public_anchor_proof.dart';
import 'package:lawvault_api/src/model/public_verification_ledger.dart';
import 'package:lawvault_api/src/model/media_type.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_verification.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicVerification {
  /// Returns a new [PublicVerification] instance.
  PublicVerification({
    required this.kind,

    required this.code,

    required this.mediaType,

    required this.sizeBytes,

    required this.sha256,

    required this.registeredAt,

    required this.ledger,

    required this.custodyEventCount,

    required this.lastIntegrityCheck,

    required this.integrity,

    required this.anchor,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final PublicVerificationKindEnum kind;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'mediaType', required: true, includeIfNull: false)
  final MediaType mediaType;

  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  @JsonKey(name: r'registeredAt', required: true, includeIfNull: true)
  final DateTime? registeredAt;

  @JsonKey(name: r'ledger', required: true, includeIfNull: false)
  final PublicVerificationLedger ledger;

  @JsonKey(name: r'custodyEventCount', required: true, includeIfNull: false)
  final int custodyEventCount;

  @JsonKey(name: r'lastIntegrityCheck', required: true, includeIfNull: true)
  final PublicVerificationLastIntegrityCheck? lastIntegrityCheck;

  @JsonKey(name: r'integrity', required: true, includeIfNull: false)
  final PublicVerificationIntegrityEnum integrity;

  /// Inclusion proof of the registration event in a public anchor batch; null until batched.
  @JsonKey(name: r'anchor', required: true, includeIfNull: true)
  final PublicAnchorProof? anchor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PublicVerification &&
          other.kind == kind &&
          other.code == code &&
          other.mediaType == mediaType &&
          other.sizeBytes == sizeBytes &&
          other.sha256 == sha256 &&
          other.registeredAt == registeredAt &&
          other.ledger == ledger &&
          other.custodyEventCount == custodyEventCount &&
          other.lastIntegrityCheck == lastIntegrityCheck &&
          other.integrity == integrity &&
          other.anchor == anchor;

  @override
  int get hashCode =>
      kind.hashCode +
      code.hashCode +
      mediaType.hashCode +
      sizeBytes.hashCode +
      sha256.hashCode +
      (registeredAt == null ? 0 : registeredAt.hashCode) +
      ledger.hashCode +
      custodyEventCount.hashCode +
      (lastIntegrityCheck == null ? 0 : lastIntegrityCheck.hashCode) +
      integrity.hashCode +
      (anchor == null ? 0 : anchor.hashCode);

  factory PublicVerification.fromJson(Map<String, dynamic> json) =>
      _$PublicVerificationFromJson(json);

  Map<String, dynamic> toJson() => _$PublicVerificationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PublicVerificationKindEnum {
  @JsonValue(r'EVIDENCE')
  EVIDENCE(r'EVIDENCE');

  const PublicVerificationKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum PublicVerificationIntegrityEnum {
  @JsonValue(r'VERIFIED')
  VERIFIED(r'VERIFIED'),
  @JsonValue(r'UNVERIFIED')
  UNVERIFIED(r'UNVERIFIED'),
  @JsonValue(r'MISMATCH')
  MISMATCH(r'MISMATCH'),
  @JsonValue(r'UNAVAILABLE')
  UNAVAILABLE(r'UNAVAILABLE');

  const PublicVerificationIntegrityEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
