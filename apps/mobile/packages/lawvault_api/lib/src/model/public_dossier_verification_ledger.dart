//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_dossier_verification_ledger.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicDossierVerificationLedger {
  /// Returns a new [PublicDossierVerificationLedger] instance.
  PublicDossierVerificationLedger({required this.state, required this.txId});

  /// CONFIRMED: the ledger record holds these PDF and manifest hashes right now.
  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final PublicDossierVerificationLedgerStateEnum state;

  @JsonKey(name: r'txId', required: true, includeIfNull: true)
  final String? txId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PublicDossierVerificationLedger &&
          other.state == state &&
          other.txId == txId;

  @override
  int get hashCode => state.hashCode + (txId == null ? 0 : txId.hashCode);

  factory PublicDossierVerificationLedger.fromJson(Map<String, dynamic> json) =>
      _$PublicDossierVerificationLedgerFromJson(json);

  Map<String, dynamic> toJson() =>
      _$PublicDossierVerificationLedgerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// CONFIRMED: the ledger record holds these PDF and manifest hashes right now.
enum PublicDossierVerificationLedgerStateEnum {
  @JsonValue(r'CONFIRMED')
  CONFIRMED(r'CONFIRMED'),
  @JsonValue(r'DIFFERS')
  DIFFERS(r'DIFFERS'),
  @JsonValue(r'UNAVAILABLE')
  UNAVAILABLE(r'UNAVAILABLE'),
  @JsonValue(r'NOT_REGISTERED')
  NOT_REGISTERED(r'NOT_REGISTERED');

  const PublicDossierVerificationLedgerStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
