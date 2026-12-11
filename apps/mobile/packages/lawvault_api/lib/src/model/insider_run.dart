//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'insider_run.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InsiderRun {
  /// Returns a new [InsiderRun] instance.
  InsiderRun({this.days = 1});

  /// Score this many IST days, ending today.
  // minimum: 1
  // maximum: 30
  @JsonKey(
    defaultValue: 1,
    name: r'days',
    required: false,
    includeIfNull: false,
  )
  final int? days;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is InsiderRun && other.days == days;

  @override
  int get hashCode => days.hashCode;

  factory InsiderRun.fromJson(Map<String, dynamic> json) =>
      _$InsiderRunFromJson(json);

  Map<String, dynamic> toJson() => _$InsiderRunToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
