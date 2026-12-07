//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_suggest_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalSuggestRequest {
  /// Returns a new [LegalSuggestRequest] instance.
  LegalSuggestRequest({this.text, this.acts});

  /// Facts to match (FIR text, evidence summary). Defaults to the case title and description.
  @JsonKey(name: r'text', required: false, includeIfNull: false)
  final String? text;

  /// Defaults to BNS, BNSS and BSA.
  @JsonKey(name: r'acts', required: false, includeIfNull: false)
  final List<String>? acts;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalSuggestRequest && other.text == text && other.acts == acts;

  @override
  int get hashCode => text.hashCode + acts.hashCode;

  factory LegalSuggestRequest.fromJson(Map<String, dynamic> json) =>
      _$LegalSuggestRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LegalSuggestRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
