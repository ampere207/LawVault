//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/anchor.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anchor_run.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnchorRun {
  /// Returns a new [AnchorRun] instance.
  AnchorRun({required this.anchor});

  /// null when there was nothing new to anchor.
  @JsonKey(name: r'anchor', required: true, includeIfNull: true)
  final Anchor? anchor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AnchorRun && other.anchor == anchor;

  @override
  int get hashCode => (anchor == null ? 0 : anchor.hashCode);

  factory AnchorRun.fromJson(Map<String, dynamic> json) =>
      _$AnchorRunFromJson(json);

  Map<String, dynamic> toJson() => _$AnchorRunToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
