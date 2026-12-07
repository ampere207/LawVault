//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// REGISTERING: RegisterDossier is queued for the ledger. FAILED: the ledger refused it.
enum DossierStatus {
  @JsonValue(r'REGISTERING')
  REGISTERING(r'REGISTERING'),
  @JsonValue(r'REGISTERED')
  REGISTERED(r'REGISTERED'),
  @JsonValue(r'FAILED')
  FAILED(r'FAILED');

  const DossierStatus(this.value);

  final String value;

  @override
  String toString() => value;
}
