//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/graph_edge.dart';
import 'package:lawvault_api/src/model/graph_node.dart';
import 'package:lawvault_api/src/model/event_chain.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'case_graph.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaseGraph {
  /// Returns a new [CaseGraph] instance.
  CaseGraph({
    required this.caseId,

    required this.nodes,

    required this.edges,

    required this.chains,
  });

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'nodes', required: true, includeIfNull: false)
  final List<GraphNode> nodes;

  @JsonKey(name: r'edges', required: true, includeIfNull: false)
  final List<GraphEdge> edges;

  @JsonKey(name: r'chains', required: true, includeIfNull: false)
  final List<EventChain> chains;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaseGraph &&
          other.caseId == caseId &&
          other.nodes == nodes &&
          other.edges == edges &&
          other.chains == chains;

  @override
  int get hashCode =>
      caseId.hashCode + nodes.hashCode + edges.hashCode + chains.hashCode;

  factory CaseGraph.fromJson(Map<String, dynamic> json) =>
      _$CaseGraphFromJson(json);

  Map<String, dynamic> toJson() => _$CaseGraphToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
