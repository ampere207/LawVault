//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sec63_field_suggested.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Sec63FieldSuggested {
  /// Returns a new [Sec63FieldSuggested] instance.
  Sec63FieldSuggested({
    required this.text,

    required this.ticks,

    required this.source_,
  });

  @JsonKey(name: r'text', required: true, includeIfNull: true)
  final String? text;

  @JsonKey(name: r'ticks', required: true, includeIfNull: true)
  final List<String>? ticks;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final String source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sec63FieldSuggested &&
          other.text == text &&
          other.ticks == ticks &&
          other.source_ == source_;

  @override
  int get hashCode =>
      (text == null ? 0 : text.hashCode) +
      (ticks == null ? 0 : ticks.hashCode) +
      source_.hashCode;

  factory Sec63FieldSuggested.fromJson(Map<String, dynamic> json) =>
      _$Sec63FieldSuggestedFromJson(json);

  Map<String, dynamic> toJson() => _$Sec63FieldSuggestedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
