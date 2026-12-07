//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sec63_certificate_template.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Sec63CertificateTemplate {
  /// Returns a new [Sec63CertificateTemplate] instance.
  Sec63CertificateTemplate({
    required this.version,

    required this.reference,

    required this.sourceKey,

    required this.sourceSha256,

    required this.heading,

    required this.title,

    required this.filledBy,

    required this.lines,
  });

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final String version;

  @JsonKey(name: r'reference', required: true, includeIfNull: false)
  final String reference;

  @JsonKey(name: r'sourceKey', required: true, includeIfNull: false)
  final String sourceKey;

  @JsonKey(name: r'sourceSha256', required: true, includeIfNull: false)
  final String sourceSha256;

  @JsonKey(name: r'heading', required: true, includeIfNull: false)
  final List<String> heading;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'filledBy', required: true, includeIfNull: false)
  final String filledBy;

  /// Printed lines; {key} marks a blank.
  @JsonKey(name: r'lines', required: true, includeIfNull: false)
  final List<String> lines;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sec63CertificateTemplate &&
          other.version == version &&
          other.reference == reference &&
          other.sourceKey == sourceKey &&
          other.sourceSha256 == sourceSha256 &&
          other.heading == heading &&
          other.title == title &&
          other.filledBy == filledBy &&
          other.lines == lines;

  @override
  int get hashCode =>
      version.hashCode +
      reference.hashCode +
      sourceKey.hashCode +
      sourceSha256.hashCode +
      heading.hashCode +
      title.hashCode +
      filledBy.hashCode +
      lines.hashCode;

  factory Sec63CertificateTemplate.fromJson(Map<String, dynamic> json) =>
      _$Sec63CertificateTemplateFromJson(json);

  Map<String, dynamic> toJson() => _$Sec63CertificateTemplateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
