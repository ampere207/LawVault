//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_keys_keys_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicKeysKeysInner {
  /// Returns a new [PublicKeysKeysInner] instance.
  PublicKeysKeysInner({
    required this.kid,

    required this.alg,

    required this.publicKey,

    required this.use,
  });

  @JsonKey(name: r'kid', required: true, includeIfNull: false)
  final String kid;

  @JsonKey(name: r'alg', required: true, includeIfNull: false)
  final PublicKeysKeysInnerAlgEnum alg;

  /// Raw 32-byte key, base64url.
  @JsonKey(name: r'publicKey', required: true, includeIfNull: false)
  final String publicKey;

  @JsonKey(name: r'use', required: true, includeIfNull: false)
  final PublicKeysKeysInnerUseEnum use;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PublicKeysKeysInner &&
          other.kid == kid &&
          other.alg == alg &&
          other.publicKey == publicKey &&
          other.use == use;

  @override
  int get hashCode =>
      kid.hashCode + alg.hashCode + publicKey.hashCode + use.hashCode;

  factory PublicKeysKeysInner.fromJson(Map<String, dynamic> json) =>
      _$PublicKeysKeysInnerFromJson(json);

  Map<String, dynamic> toJson() => _$PublicKeysKeysInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PublicKeysKeysInnerAlgEnum {
  @JsonValue(r'Ed25519')
  ed25519(r'Ed25519');

  const PublicKeysKeysInnerAlgEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum PublicKeysKeysInnerUseEnum {
  @JsonValue(r'qr')
  qr(r'qr'),
  @JsonValue(r'dossier')
  dossier(r'dossier');

  const PublicKeysKeysInnerUseEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
