//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'graph_node.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GraphNode {
  /// Returns a new [GraphNode] instance.
  GraphNode({
    required this.id,

    required this.type,

    required this.label,

    required this.props,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final GraphNodeTypeEnum type;

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'props', required: true, includeIfNull: false)
  final Map<String, Object?> props;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GraphNode &&
          other.id == id &&
          other.type == type &&
          other.label == label &&
          other.props == props;

  @override
  int get hashCode =>
      id.hashCode + type.hashCode + label.hashCode + props.hashCode;

  factory GraphNode.fromJson(Map<String, dynamic> json) =>
      _$GraphNodeFromJson(json);

  Map<String, dynamic> toJson() => _$GraphNodeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum GraphNodeTypeEnum {
  @JsonValue(r'EVIDENCE')
  EVIDENCE(r'EVIDENCE'),
  @JsonValue(r'DEVICE')
  DEVICE(r'DEVICE'),
  @JsonValue(r'PERSON')
  PERSON(r'PERSON'),
  @JsonValue(r'LOCATION')
  LOCATION(r'LOCATION'),
  @JsonValue(r'ENTITY')
  ENTITY(r'ENTITY'),
  @JsonValue(r'EVENT')
  EVENT(r'EVENT'),
  @JsonValue(r'OTHER')
  OTHER(r'OTHER');

  const GraphNodeTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
