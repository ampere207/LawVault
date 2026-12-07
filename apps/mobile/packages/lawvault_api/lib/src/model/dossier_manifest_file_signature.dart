//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier_manifest_file_signature.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DossierManifestFileSignature {
  /// Returns a new [DossierManifestFileSignature] instance.
  DossierManifestFileSignature({
    required this.alg,

    required this.kid,

    required this.value,
  });

  @JsonKey(name: r'alg', required: true, includeIfNull: false)
  final DossierManifestFileSignatureAlgEnum alg;

  @JsonKey(name: r'kid', required: true, includeIfNull: false)
  final String kid;

  /// base64url signature over the JCS-canonical manifest bytes.
  @JsonKey(name: r'value', required: true, includeIfNull: false)
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DossierManifestFileSignature &&
          other.alg == alg &&
          other.kid == kid &&
          other.value == value;

  @override
  int get hashCode => alg.hashCode + kid.hashCode + value.hashCode;

  factory DossierManifestFileSignature.fromJson(Map<String, dynamic> json) =>
      _$DossierManifestFileSignatureFromJson(json);

  Map<String, dynamic> toJson() => _$DossierManifestFileSignatureToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DossierManifestFileSignatureAlgEnum {
  @JsonValue(r'Ed25519')
  ed25519(r'Ed25519');

  const DossierManifestFileSignatureAlgEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
