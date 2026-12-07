//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/dossier_manifest_tsa.dart';
import 'package:lawvault_api/src/model/dossier_manifest_warnings_inner.dart';
import 'package:lawvault_api/src/model/dossier_manifest_items_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier_manifest.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DossierManifest {
  /// Returns a new [DossierManifest] instance.
  DossierManifest({
    required this.format,

    required this.dossierId,

    required this.code,

    required this.caseCode,

    required this.generatedAt,

    required this.generator,

    required this.ruleSet,

    required this.contentSha256,

    required this.pdfSha256,

    required this.signerCertSha256,

    required this.tsa,

    required this.items,

    required this.warnings,
  });

  @JsonKey(name: r'format', required: true, includeIfNull: false)
  final DossierManifestFormatEnum format;

  @JsonKey(name: r'dossierId', required: true, includeIfNull: false)
  final String dossierId;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'caseCode', required: true, includeIfNull: false)
  final String caseCode;

  @JsonKey(name: r'generatedAt', required: true, includeIfNull: false)
  final DateTime generatedAt;

  @JsonKey(name: r'generator', required: true, includeIfNull: false)
  final String generator;

  @JsonKey(name: r'ruleSet', required: true, includeIfNull: false)
  final String ruleSet;

  @JsonKey(name: r'contentSha256', required: true, includeIfNull: false)
  final String contentSha256;

  @JsonKey(name: r'pdfSha256', required: true, includeIfNull: false)
  final String pdfSha256;

  @JsonKey(name: r'signerCertSha256', required: true, includeIfNull: false)
  final String signerCertSha256;

  @JsonKey(name: r'tsa', required: true, includeIfNull: true)
  final DossierManifestTsa? tsa;

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<DossierManifestItemsInner> items;

  @JsonKey(name: r'warnings', required: true, includeIfNull: false)
  final List<DossierManifestWarningsInner> warnings;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DossierManifest &&
          other.format == format &&
          other.dossierId == dossierId &&
          other.code == code &&
          other.caseCode == caseCode &&
          other.generatedAt == generatedAt &&
          other.generator == generator &&
          other.ruleSet == ruleSet &&
          other.contentSha256 == contentSha256 &&
          other.pdfSha256 == pdfSha256 &&
          other.signerCertSha256 == signerCertSha256 &&
          other.tsa == tsa &&
          other.items == items &&
          other.warnings == warnings;

  @override
  int get hashCode =>
      format.hashCode +
      dossierId.hashCode +
      code.hashCode +
      caseCode.hashCode +
      generatedAt.hashCode +
      generator.hashCode +
      ruleSet.hashCode +
      contentSha256.hashCode +
      pdfSha256.hashCode +
      signerCertSha256.hashCode +
      (tsa == null ? 0 : tsa.hashCode) +
      items.hashCode +
      warnings.hashCode;

  factory DossierManifest.fromJson(Map<String, dynamic> json) =>
      _$DossierManifestFromJson(json);

  Map<String, dynamic> toJson() => _$DossierManifestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DossierManifestFormatEnum {
  @JsonValue(r'lawvault-dossier-manifest/1')
  lawvaultDossierManifestSlash1(r'lawvault-dossier-manifest/1');

  const DossierManifestFormatEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
