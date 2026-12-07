//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/dossier_manifest_file_signature.dart';
import 'package:lawvault_api/src/model/dossier_manifest.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier_manifest_file.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DossierManifestFile {
  /// Returns a new [DossierManifestFile] instance.
  DossierManifestFile({required this.manifest, required this.signature});

  @JsonKey(name: r'manifest', required: true, includeIfNull: false)
  final DossierManifest manifest;

  @JsonKey(name: r'signature', required: true, includeIfNull: false)
  final DossierManifestFileSignature signature;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DossierManifestFile &&
          other.manifest == manifest &&
          other.signature == signature;

  @override
  int get hashCode => manifest.hashCode + signature.hashCode;

  factory DossierManifestFile.fromJson(Map<String, dynamic> json) =>
      _$DossierManifestFileFromJson(json);

  Map<String, dynamic> toJson() => _$DossierManifestFileToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
