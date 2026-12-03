// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'case_graph.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CaseGraphCWProxy {
  CaseGraph caseId(String caseId);

  CaseGraph nodes(List<GraphNode> nodes);

  CaseGraph edges(List<GraphEdge> edges);

  CaseGraph chains(List<EventChain> chains);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseGraph(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseGraph(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseGraph call({
    String caseId,
    List<GraphNode> nodes,
    List<GraphEdge> edges,
    List<EventChain> chains,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCaseGraph.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCaseGraph.copyWith.fieldName(...)`
class _$CaseGraphCWProxyImpl implements _$CaseGraphCWProxy {
  const _$CaseGraphCWProxyImpl(this._value);

  final CaseGraph _value;

  @override
  CaseGraph caseId(String caseId) => this(caseId: caseId);

  @override
  CaseGraph nodes(List<GraphNode> nodes) => this(nodes: nodes);

  @override
  CaseGraph edges(List<GraphEdge> edges) => this(edges: edges);

  @override
  CaseGraph chains(List<EventChain> chains) => this(chains: chains);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CaseGraph(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CaseGraph(...).copyWith(id: 12, name: "My name")
  /// ````
  CaseGraph call({
    Object? caseId = const $CopyWithPlaceholder(),
    Object? nodes = const $CopyWithPlaceholder(),
    Object? edges = const $CopyWithPlaceholder(),
    Object? chains = const $CopyWithPlaceholder(),
  }) {
    return CaseGraph(
      caseId: caseId == const $CopyWithPlaceholder()
          ? _value.caseId
          // ignore: cast_nullable_to_non_nullable
          : caseId as String,
      nodes: nodes == const $CopyWithPlaceholder()
          ? _value.nodes
          // ignore: cast_nullable_to_non_nullable
          : nodes as List<GraphNode>,
      edges: edges == const $CopyWithPlaceholder()
          ? _value.edges
          // ignore: cast_nullable_to_non_nullable
          : edges as List<GraphEdge>,
      chains: chains == const $CopyWithPlaceholder()
          ? _value.chains
          // ignore: cast_nullable_to_non_nullable
          : chains as List<EventChain>,
    );
  }
}

extension $CaseGraphCopyWith on CaseGraph {
  /// Returns a callable class that can be used as follows: `instanceOfCaseGraph.copyWith(...)` or like so:`instanceOfCaseGraph.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CaseGraphCWProxy get copyWith => _$CaseGraphCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaseGraph _$CaseGraphFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CaseGraph', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['caseId', 'nodes', 'edges', 'chains'],
      );
      final val = CaseGraph(
        caseId: $checkedConvert('caseId', (v) => v as String),
        nodes: $checkedConvert(
          'nodes',
          (v) => (v as List<dynamic>)
              .map((e) => GraphNode.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        edges: $checkedConvert(
          'edges',
          (v) => (v as List<dynamic>)
              .map((e) => GraphEdge.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        chains: $checkedConvert(
          'chains',
          (v) => (v as List<dynamic>)
              .map((e) => EventChain.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CaseGraphToJson(CaseGraph instance) => <String, dynamic>{
  'caseId': instance.caseId,
  'nodes': instance.nodes.map((e) => e.toJson()).toList(),
  'edges': instance.edges.map((e) => e.toJson()).toList(),
  'chains': instance.chains.map((e) => e.toJson()).toList(),
};
