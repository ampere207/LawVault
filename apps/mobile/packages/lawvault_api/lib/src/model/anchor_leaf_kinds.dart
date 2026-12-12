//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anchor_leaf_kinds.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnchorLeafKinds {
  /// Returns a new [AnchorLeafKinds] instance.
  AnchorLeafKinds({
    required this.custody,

    required this.dossier,

    required this.auditBatch,
  });

  @JsonKey(name: r'custody', required: true, includeIfNull: false)
  final int custody;

  @JsonKey(name: r'dossier', required: true, includeIfNull: false)
  final int dossier;

  @JsonKey(name: r'auditBatch', required: true, includeIfNull: false)
  final int auditBatch;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnchorLeafKinds &&
          other.custody == custody &&
          other.dossier == dossier &&
          other.auditBatch == auditBatch;

  @override
  int get hashCode => custody.hashCode + dossier.hashCode + auditBatch.hashCode;

  factory AnchorLeafKinds.fromJson(Map<String, dynamic> json) =>
      _$AnchorLeafKindsFromJson(json);

  Map<String, dynamic> toJson() => _$AnchorLeafKindsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
