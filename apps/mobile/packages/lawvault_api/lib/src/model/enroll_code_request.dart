//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'enroll_code_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EnrollCodeRequest {
  /// Returns a new [EnrollCodeRequest] instance.
  EnrollCodeRequest({required this.userId});

  /// The officer who will enrol a phone with this code.
  @JsonKey(name: r'userId', required: true, includeIfNull: false)
  final String userId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnrollCodeRequest && other.userId == userId;

  @override
  int get hashCode => userId.hashCode;

  factory EnrollCodeRequest.fromJson(Map<String, dynamic> json) =>
      _$EnrollCodeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EnrollCodeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
