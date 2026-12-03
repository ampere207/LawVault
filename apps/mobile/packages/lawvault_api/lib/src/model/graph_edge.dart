//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/graph_provenance.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'graph_edge.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GraphEdge {
  /// Returns a new [GraphEdge] instance.
  GraphEdge({
    required this.id,

    required this.type,

    required this.source_,

    required this.target,

    required this.provenance,

    required this.props,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// IN_CASE, CAPTURED_BY, COLLECTED_BY, AT, MENTIONS, DERIVED_FROM, SAME_HASH, NEAR_DUPLICATE, TEMPORAL_NEAR, CORRELATED, PART_OF
  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final String source_;

  @JsonKey(name: r'target', required: true, includeIfNull: false)
  final String target;

  @JsonKey(name: r'provenance', required: true, includeIfNull: false)
  final GraphProvenance provenance;

  /// Where the edge comes from: source field, analysisRunId, suggestionId, model version, reviewer.
  @JsonKey(name: r'props', required: true, includeIfNull: false)
  final Map<String, Object?> props;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GraphEdge &&
          other.id == id &&
          other.type == type &&
          other.source_ == source_ &&
          other.target == target &&
          other.provenance == provenance &&
          other.props == props;

  @override
  int get hashCode =>
      id.hashCode +
      type.hashCode +
      source_.hashCode +
      target.hashCode +
      provenance.hashCode +
      props.hashCode;

  factory GraphEdge.fromJson(Map<String, dynamic> json) =>
      _$GraphEdgeFromJson(json);

  Map<String, dynamic> toJson() => _$GraphEdgeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
