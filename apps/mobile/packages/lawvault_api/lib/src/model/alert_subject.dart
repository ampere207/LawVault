//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'alert_subject.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AlertSubject {
  /// Returns a new [AlertSubject] instance.
  AlertSubject({required this.id, required this.name, required this.roles});

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'roles', required: true, includeIfNull: false)
  final List<String> roles;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlertSubject &&
          other.id == id &&
          other.name == name &&
          other.roles == roles;

  @override
  int get hashCode => id.hashCode + name.hashCode + roles.hashCode;

  factory AlertSubject.fromJson(Map<String, dynamic> json) =>
      _$AlertSubjectFromJson(json);

  Map<String, dynamic> toJson() => _$AlertSubjectToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
