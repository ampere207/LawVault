//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'merkle_step.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MerkleStep {
  /// Returns a new [MerkleStep] instance.
  MerkleStep({required this.sibling, required this.position});

  @JsonKey(name: r'sibling', required: true, includeIfNull: false)
  final String sibling;

  @JsonKey(name: r'position', required: true, includeIfNull: false)
  final MerkleStepPositionEnum position;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MerkleStep &&
          other.sibling == sibling &&
          other.position == position;

  @override
  int get hashCode => sibling.hashCode + position.hashCode;

  factory MerkleStep.fromJson(Map<String, dynamic> json) =>
      _$MerkleStepFromJson(json);

  Map<String, dynamic> toJson() => _$MerkleStepToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MerkleStepPositionEnum {
  @JsonValue(r'left')
  left(r'left'),
  @JsonValue(r'right')
  right(r'right');

  const MerkleStepPositionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
