//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/sec63_values.dart';
import 'package:lawvault_api/src/model/sec63_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_sec63_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveSec63Request {
  /// Returns a new [SaveSec63Request] instance.
  SaveSec63Request({
    required this.fields,

    required this.status,

    required this.baseVersion,
  });

  @JsonKey(name: r'fields', required: true, includeIfNull: false)
  final Sec63Values fields;

  /// FINAL: the text is ready for the named person to sign on paper. Needs every required field.
  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final Sec63Status status;

  /// Latest version the editor started from (0 if none); a stale base is refused.
  // minimum: 0
  @JsonKey(name: r'baseVersion', required: true, includeIfNull: false)
  final int baseVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveSec63Request &&
          other.fields == fields &&
          other.status == status &&
          other.baseVersion == baseVersion;

  @override
  int get hashCode => fields.hashCode + status.hashCode + baseVersion.hashCode;

  factory SaveSec63Request.fromJson(Map<String, dynamic> json) =>
      _$SaveSec63RequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveSec63RequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
