//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sec63_values.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Sec63Values {
  /// Returns a new [Sec63Values] instance.
  Sec63Values({required this.text, required this.ticks});

  @JsonKey(name: r'text', required: true, includeIfNull: false)
  final Map<String, String> text;

  @JsonKey(name: r'ticks', required: true, includeIfNull: false)
  final Map<String, List<String>> ticks;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sec63Values && other.text == text && other.ticks == ticks;

  @override
  int get hashCode => text.hashCode + ticks.hashCode;

  factory Sec63Values.fromJson(Map<String, dynamic> json) =>
      _$Sec63ValuesFromJson(json);

  Map<String, dynamic> toJson() => _$Sec63ValuesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
