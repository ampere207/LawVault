//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier_manifest_tsa.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DossierManifestTsa {
  /// Returns a new [DossierManifestTsa] instance.
  DossierManifestTsa({
    required this.name,

    required this.genTime,

    required this.tokenSha256,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'genTime', required: true, includeIfNull: false)
  final DateTime genTime;

  @JsonKey(name: r'tokenSha256', required: true, includeIfNull: false)
  final String tokenSha256;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DossierManifestTsa &&
          other.name == name &&
          other.genTime == genTime &&
          other.tokenSha256 == tokenSha256;

  @override
  int get hashCode => name.hashCode + genTime.hashCode + tokenSha256.hashCode;

  factory DossierManifestTsa.fromJson(Map<String, dynamic> json) =>
      _$DossierManifestTsaFromJson(json);

  Map<String, dynamic> toJson() => _$DossierManifestTsaToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
