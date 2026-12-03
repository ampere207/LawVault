//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'revoke_sessions_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RevokeSessionsResponse {
  /// Returns a new [RevokeSessionsResponse] instance.
  RevokeSessionsResponse({required this.revoked});

  @JsonKey(name: r'revoked', required: true, includeIfNull: false)
  final int revoked;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RevokeSessionsResponse && other.revoked == revoked;

  @override
  int get hashCode => revoked.hashCode;

  factory RevokeSessionsResponse.fromJson(Map<String, dynamic> json) =>
      _$RevokeSessionsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RevokeSessionsResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
