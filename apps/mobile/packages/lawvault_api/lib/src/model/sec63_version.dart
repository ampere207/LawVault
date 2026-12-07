//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/sec63_values.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/sec63_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sec63_version.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Sec63Version {
  /// Returns a new [Sec63Version] instance.
  Sec63Version({
    required this.version,

    required this.status,

    required this.templateVersion,

    required this.fields,

    required this.contentSha256,

    required this.author,

    required this.createdAt,
  });

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final Sec63Status status;

  @JsonKey(name: r'templateVersion', required: true, includeIfNull: false)
  final String templateVersion;

  @JsonKey(name: r'fields', required: true, includeIfNull: false)
  final Sec63Values fields;

  @JsonKey(name: r'contentSha256', required: true, includeIfNull: false)
  final String contentSha256;

  @JsonKey(name: r'author', required: true, includeIfNull: true)
  final PersonRef? author;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sec63Version &&
          other.version == version &&
          other.status == status &&
          other.templateVersion == templateVersion &&
          other.fields == fields &&
          other.contentSha256 == contentSha256 &&
          other.author == author &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      version.hashCode +
      status.hashCode +
      templateVersion.hashCode +
      fields.hashCode +
      contentSha256.hashCode +
      (author == null ? 0 : author.hashCode) +
      createdAt.hashCode;

  factory Sec63Version.fromJson(Map<String, dynamic> json) =>
      _$Sec63VersionFromJson(json);

  Map<String, dynamic> toJson() => _$Sec63VersionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
