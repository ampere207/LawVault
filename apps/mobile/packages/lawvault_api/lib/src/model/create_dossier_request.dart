//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_dossier_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateDossierRequest {
  /// Returns a new [CreateDossierRequest] instance.
  CreateDossierRequest({this.evidenceIds});

  /// Items to include; default every item of the case that has not been disposed.
  @JsonKey(name: r'evidenceIds', required: false, includeIfNull: false)
  final List<String>? evidenceIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateDossierRequest && other.evidenceIds == evidenceIds;

  @override
  int get hashCode => evidenceIds.hashCode;

  factory CreateDossierRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateDossierRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateDossierRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
