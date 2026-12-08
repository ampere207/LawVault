//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'copilot_stream_event_one_of2.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CopilotStreamEventOneOf2 {
  /// Returns a new [CopilotStreamEventOneOf2] instance.
  CopilotStreamEventOneOf2({
    required this.type,

    required this.code,

    required this.title,
  });

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final CopilotStreamEventOneOf2TypeEnum type;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CopilotStreamEventOneOf2 &&
          other.type == type &&
          other.code == code &&
          other.title == title;

  @override
  int get hashCode => type.hashCode + code.hashCode + title.hashCode;

  factory CopilotStreamEventOneOf2.fromJson(Map<String, dynamic> json) =>
      _$CopilotStreamEventOneOf2FromJson(json);

  Map<String, dynamic> toJson() => _$CopilotStreamEventOneOf2ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CopilotStreamEventOneOf2TypeEnum {
  @JsonValue(r'error')
  error(r'error');

  const CopilotStreamEventOneOf2TypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
