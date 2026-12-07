//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/sec63_certificate_context_inner.dart';
import 'package:lawvault_api/src/model/sec63_part.dart';
import 'package:lawvault_api/src/model/sec63_version.dart';
import 'package:lawvault_api/src/model/sec63_certificate_template.dart';
import 'package:lawvault_api/src/model/sec63_certificate_history_inner.dart';
import 'package:lawvault_api/src/model/sec63_field.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sec63_certificate.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Sec63Certificate {
  /// Returns a new [Sec63Certificate] instance.
  Sec63Certificate({
    required this.evidenceId,

    required this.evidenceCode,

    required this.part_,

    required this.template,

    required this.fields,

    required this.context,

    required this.latest,

    required this.history,

    required this.canEdit,

    required this.notice,
  });

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'evidenceCode', required: true, includeIfNull: false)
  final String evidenceCode;

  @JsonKey(name: r'part', required: true, includeIfNull: false)
  final Sec63Part part_;

  @JsonKey(name: r'template', required: true, includeIfNull: false)
  final Sec63CertificateTemplate template;

  @JsonKey(name: r'fields', required: true, includeIfNull: false)
  final List<Sec63Field> fields;

  @JsonKey(name: r'context', required: true, includeIfNull: false)
  final List<Sec63CertificateContextInner> context;

  @JsonKey(name: r'latest', required: true, includeIfNull: true)
  final Sec63Version? latest;

  @JsonKey(name: r'history', required: true, includeIfNull: false)
  final List<Sec63CertificateHistoryInner> history;

  @JsonKey(name: r'canEdit', required: true, includeIfNull: false)
  final bool canEdit;

  @JsonKey(name: r'notice', required: true, includeIfNull: false)
  final String notice;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sec63Certificate &&
          other.evidenceId == evidenceId &&
          other.evidenceCode == evidenceCode &&
          other.part_ == part_ &&
          other.template == template &&
          other.fields == fields &&
          other.context == context &&
          other.latest == latest &&
          other.history == history &&
          other.canEdit == canEdit &&
          other.notice == notice;

  @override
  int get hashCode =>
      evidenceId.hashCode +
      evidenceCode.hashCode +
      part_.hashCode +
      template.hashCode +
      fields.hashCode +
      context.hashCode +
      (latest == null ? 0 : latest.hashCode) +
      history.hashCode +
      canEdit.hashCode +
      notice.hashCode;

  factory Sec63Certificate.fromJson(Map<String, dynamic> json) =>
      _$Sec63CertificateFromJson(json);

  Map<String, dynamic> toJson() => _$Sec63CertificateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
