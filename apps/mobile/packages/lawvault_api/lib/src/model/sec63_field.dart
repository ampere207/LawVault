//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/sec63_field_suggested.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sec63_field.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Sec63Field {
  /// Returns a new [Sec63Field] instance.
  Sec63Field({
    required this.key,

    required this.label,

    required this.type,

    required this.required_,

    required this.options,

    required this.requiredWhen,

    required this.suggested,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final Sec63FieldTypeEnum type;

  @JsonKey(name: r'required', required: true, includeIfNull: false)
  final bool required_;

  @JsonKey(name: r'options', required: true, includeIfNull: true)
  final List<String>? options;

  @JsonKey(name: r'requiredWhen', required: true, includeIfNull: true)
  final Map<String, String>? requiredWhen;

  @JsonKey(name: r'suggested', required: true, includeIfNull: true)
  final Sec63FieldSuggested? suggested;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sec63Field &&
          other.key == key &&
          other.label == label &&
          other.type == type &&
          other.required_ == required_ &&
          other.options == options &&
          other.requiredWhen == requiredWhen &&
          other.suggested == suggested;

  @override
  int get hashCode =>
      key.hashCode +
      label.hashCode +
      type.hashCode +
      required_.hashCode +
      (options == null ? 0 : options.hashCode) +
      (requiredWhen == null ? 0 : requiredWhen.hashCode) +
      (suggested == null ? 0 : suggested.hashCode);

  factory Sec63Field.fromJson(Map<String, dynamic> json) =>
      _$Sec63FieldFromJson(json);

  Map<String, dynamic> toJson() => _$Sec63FieldToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum Sec63FieldTypeEnum {
  @JsonValue(r'text')
  text(r'text'),
  @JsonValue(r'multi')
  multi(r'multi'),
  @JsonValue(r'date')
  date(r'date'),
  @JsonValue(r'time')
  time(r'time');

  const Sec63FieldTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
