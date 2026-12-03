// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'graph_node.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GraphNodeCWProxy {
  GraphNode id(String id);

  GraphNode type(GraphNodeTypeEnum type);

  GraphNode label(String label);

  GraphNode props(Map<String, Object?> props);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GraphNode(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GraphNode(...).copyWith(id: 12, name: "My name")
  /// ````
  GraphNode call({
    String id,
    GraphNodeTypeEnum type,
    String label,
    Map<String, Object?> props,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGraphNode.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGraphNode.copyWith.fieldName(...)`
class _$GraphNodeCWProxyImpl implements _$GraphNodeCWProxy {
  const _$GraphNodeCWProxyImpl(this._value);

  final GraphNode _value;

  @override
  GraphNode id(String id) => this(id: id);

  @override
  GraphNode type(GraphNodeTypeEnum type) => this(type: type);

  @override
  GraphNode label(String label) => this(label: label);

  @override
  GraphNode props(Map<String, Object?> props) => this(props: props);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GraphNode(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GraphNode(...).copyWith(id: 12, name: "My name")
  /// ````
  GraphNode call({
    Object? id = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? props = const $CopyWithPlaceholder(),
  }) {
    return GraphNode(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      type: type == const $CopyWithPlaceholder()
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as GraphNodeTypeEnum,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      props: props == const $CopyWithPlaceholder()
          ? _value.props
          // ignore: cast_nullable_to_non_nullable
          : props as Map<String, Object?>,
    );
  }
}

extension $GraphNodeCopyWith on GraphNode {
  /// Returns a callable class that can be used as follows: `instanceOfGraphNode.copyWith(...)` or like so:`instanceOfGraphNode.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GraphNodeCWProxy get copyWith => _$GraphNodeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GraphNode _$GraphNodeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GraphNode', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'type', 'label', 'props']);
      final val = GraphNode(
        id: $checkedConvert('id', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(_$GraphNodeTypeEnumEnumMap, v),
        ),
        label: $checkedConvert('label', (v) => v as String),
        props: $checkedConvert('props', (v) => v as Map<String, dynamic>),
      );
      return val;
    });

Map<String, dynamic> _$GraphNodeToJson(GraphNode instance) => <String, dynamic>{
  'id': instance.id,
  'type': _$GraphNodeTypeEnumEnumMap[instance.type]!,
  'label': instance.label,
  'props': instance.props,
};

const _$GraphNodeTypeEnumEnumMap = {
  GraphNodeTypeEnum.EVIDENCE: 'EVIDENCE',
  GraphNodeTypeEnum.DEVICE: 'DEVICE',
  GraphNodeTypeEnum.PERSON: 'PERSON',
  GraphNodeTypeEnum.LOCATION: 'LOCATION',
  GraphNodeTypeEnum.ENTITY: 'ENTITY',
  GraphNodeTypeEnum.EVENT: 'EVENT',
  GraphNodeTypeEnum.OTHER: 'OTHER',
};
