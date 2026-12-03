// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_chain.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EventChainCWProxy {
  EventChain id(String id);

  EventChain community(int community);

  EventChain label(String label);

  EventChain start(String? start);

  EventChain end(String? end);

  EventChain confidence(num confidence);

  EventChain untimed(List<String> untimed);

  EventChain steps(List<ChainStep> steps);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EventChain(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EventChain(...).copyWith(id: 12, name: "My name")
  /// ````
  EventChain call({
    String id,
    int community,
    String label,
    String? start,
    String? end,
    num confidence,
    List<String> untimed,
    List<ChainStep> steps,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEventChain.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEventChain.copyWith.fieldName(...)`
class _$EventChainCWProxyImpl implements _$EventChainCWProxy {
  const _$EventChainCWProxyImpl(this._value);

  final EventChain _value;

  @override
  EventChain id(String id) => this(id: id);

  @override
  EventChain community(int community) => this(community: community);

  @override
  EventChain label(String label) => this(label: label);

  @override
  EventChain start(String? start) => this(start: start);

  @override
  EventChain end(String? end) => this(end: end);

  @override
  EventChain confidence(num confidence) => this(confidence: confidence);

  @override
  EventChain untimed(List<String> untimed) => this(untimed: untimed);

  @override
  EventChain steps(List<ChainStep> steps) => this(steps: steps);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EventChain(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EventChain(...).copyWith(id: 12, name: "My name")
  /// ````
  EventChain call({
    Object? id = const $CopyWithPlaceholder(),
    Object? community = const $CopyWithPlaceholder(),
    Object? label = const $CopyWithPlaceholder(),
    Object? start = const $CopyWithPlaceholder(),
    Object? end = const $CopyWithPlaceholder(),
    Object? confidence = const $CopyWithPlaceholder(),
    Object? untimed = const $CopyWithPlaceholder(),
    Object? steps = const $CopyWithPlaceholder(),
  }) {
    return EventChain(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      community: community == const $CopyWithPlaceholder()
          ? _value.community
          // ignore: cast_nullable_to_non_nullable
          : community as int,
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      start: start == const $CopyWithPlaceholder()
          ? _value.start
          // ignore: cast_nullable_to_non_nullable
          : start as String?,
      end: end == const $CopyWithPlaceholder()
          ? _value.end
          // ignore: cast_nullable_to_non_nullable
          : end as String?,
      confidence: confidence == const $CopyWithPlaceholder()
          ? _value.confidence
          // ignore: cast_nullable_to_non_nullable
          : confidence as num,
      untimed: untimed == const $CopyWithPlaceholder()
          ? _value.untimed
          // ignore: cast_nullable_to_non_nullable
          : untimed as List<String>,
      steps: steps == const $CopyWithPlaceholder()
          ? _value.steps
          // ignore: cast_nullable_to_non_nullable
          : steps as List<ChainStep>,
    );
  }
}

extension $EventChainCopyWith on EventChain {
  /// Returns a callable class that can be used as follows: `instanceOfEventChain.copyWith(...)` or like so:`instanceOfEventChain.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EventChainCWProxy get copyWith => _$EventChainCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventChain _$EventChainFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EventChain', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'community',
          'label',
          'start',
          'end',
          'confidence',
          'untimed',
          'steps',
        ],
      );
      final val = EventChain(
        id: $checkedConvert('id', (v) => v as String),
        community: $checkedConvert('community', (v) => (v as num).toInt()),
        label: $checkedConvert('label', (v) => v as String),
        start: $checkedConvert('start', (v) => v as String?),
        end: $checkedConvert('end', (v) => v as String?),
        confidence: $checkedConvert('confidence', (v) => v as num),
        untimed: $checkedConvert(
          'untimed',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        steps: $checkedConvert(
          'steps',
          (v) => (v as List<dynamic>)
              .map((e) => ChainStep.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$EventChainToJson(EventChain instance) =>
    <String, dynamic>{
      'id': instance.id,
      'community': instance.community,
      'label': instance.label,
      'start': instance.start,
      'end': instance.end,
      'confidence': instance.confidence,
      'untimed': instance.untimed,
      'steps': instance.steps.map((e) => e.toJson()).toList(),
    };
