// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anchor_run.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnchorRunCWProxy {
  AnchorRun anchor(Anchor? anchor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorRun(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorRun(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorRun call({Anchor? anchor});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnchorRun.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnchorRun.copyWith.fieldName(...)`
class _$AnchorRunCWProxyImpl implements _$AnchorRunCWProxy {
  const _$AnchorRunCWProxyImpl(this._value);

  final AnchorRun _value;

  @override
  AnchorRun anchor(Anchor? anchor) => this(anchor: anchor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorRun(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorRun(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorRun call({Object? anchor = const $CopyWithPlaceholder()}) {
    return AnchorRun(
      anchor: anchor == const $CopyWithPlaceholder()
          ? _value.anchor
          // ignore: cast_nullable_to_non_nullable
          : anchor as Anchor?,
    );
  }
}

extension $AnchorRunCopyWith on AnchorRun {
  /// Returns a callable class that can be used as follows: `instanceOfAnchorRun.copyWith(...)` or like so:`instanceOfAnchorRun.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnchorRunCWProxy get copyWith => _$AnchorRunCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnchorRun _$AnchorRunFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnchorRun', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['anchor']);
      final val = AnchorRun(
        anchor: $checkedConvert(
          'anchor',
          (v) => v == null ? null : Anchor.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AnchorRunToJson(AnchorRun instance) => <String, dynamic>{
  'anchor': instance.anchor?.toJson(),
};
