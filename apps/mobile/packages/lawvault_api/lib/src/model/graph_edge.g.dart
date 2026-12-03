// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'graph_edge.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GraphEdgeCWProxy {
  GraphEdge id(String id);

  GraphEdge type(String type);

  GraphEdge source_(String source_);

  GraphEdge target(String target);

  GraphEdge provenance(GraphProvenance provenance);

  GraphEdge props(Map<String, Object?> props);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GraphEdge(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GraphEdge(...).copyWith(id: 12, name: "My name")
  /// ````
  GraphEdge call({
    String id,
    String type,
    String source_,
    String target,
    GraphProvenance provenance,
    Map<String, Object?> props,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGraphEdge.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGraphEdge.copyWith.fieldName(...)`
class _$GraphEdgeCWProxyImpl implements _$GraphEdgeCWProxy {
  const _$GraphEdgeCWProxyImpl(this._value);

  final GraphEdge _value;

  @override
  GraphEdge id(String id) => this(id: id);

  @override
  GraphEdge type(String type) => this(type: type);

  @override
  GraphEdge source_(String source_) => this(source_: source_);

  @override
  GraphEdge target(String target) => this(target: target);

  @override
  GraphEdge provenance(GraphProvenance provenance) =>
      this(provenance: provenance);

  @override
  GraphEdge props(Map<String, Object?> props) => this(props: props);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GraphEdge(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GraphEdge(...).copyWith(id: 12, name: "My name")
  /// ````
  GraphEdge call({
    Object? id = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? target = const $CopyWithPlaceholder(),
    Object? provenance = const $CopyWithPlaceholder(),
    Object? props = const $CopyWithPlaceholder(),
  }) {
    return GraphEdge(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as String,
      target: target == const $CopyWithPlaceholder()
          ? _value.target
          // ignore: cast_nullable_to_non_nullable
          : target as String,
      provenance: provenance == const $CopyWithPlaceholder()
          ? _value.provenance
          // ignore: cast_nullable_to_non_nullable
          : provenance as GraphProvenance,
      props: props == const $CopyWithPlaceholder()
          ? _value.props
          // ignore: cast_nullable_to_non_nullable
          : props as Map<String, Object?>,
    );
  }
}

extension $GraphEdgeCopyWith on GraphEdge {
  /// Returns a callable class that can be used as follows: `instanceOfGraphEdge.copyWith(...)` or like so:`instanceOfGraphEdge.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GraphEdgeCWProxy get copyWith => _$GraphEdgeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GraphEdge _$GraphEdgeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GraphEdge', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'type',
          'source',
          'target',
          'provenance',
          'props',
        ],
      );
      final val = GraphEdge(
        id: $checkedConvert('id', (v) => v as String),
        type: $checkedConvert('type', (v) => v as String),
        source_: $checkedConvert('source', (v) => v as String),
        target: $checkedConvert('target', (v) => v as String),
        provenance: $checkedConvert(
          'provenance',
          (v) => $enumDecode(_$GraphProvenanceEnumMap, v),
        ),
        props: $checkedConvert('props', (v) => v as Map<String, dynamic>),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$GraphEdgeToJson(GraphEdge instance) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'source': instance.source_,
  'target': instance.target,
  'provenance': _$GraphProvenanceEnumMap[instance.provenance]!,
  'props': instance.props,
};

const _$GraphProvenanceEnumMap = {
  GraphProvenance.OBSERVED: 'OBSERVED',
  GraphProvenance.ALGORITHMIC: 'ALGORITHMIC',
  GraphProvenance.HUMAN_CONFIRMED: 'HUMAN_CONFIRMED',
};
