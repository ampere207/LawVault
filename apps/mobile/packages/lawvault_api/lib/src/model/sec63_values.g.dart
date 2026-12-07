// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sec63_values.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$Sec63ValuesCWProxy {
  Sec63Values text(Map<String, String> text);

  Sec63Values ticks(Map<String, List<String>> ticks);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63Values(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63Values(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63Values call({Map<String, String> text, Map<String, List<String>> ticks});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSec63Values.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSec63Values.copyWith.fieldName(...)`
class _$Sec63ValuesCWProxyImpl implements _$Sec63ValuesCWProxy {
  const _$Sec63ValuesCWProxyImpl(this._value);

  final Sec63Values _value;

  @override
  Sec63Values text(Map<String, String> text) => this(text: text);

  @override
  Sec63Values ticks(Map<String, List<String>> ticks) => this(ticks: ticks);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63Values(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63Values(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63Values call({
    Object? text = const $CopyWithPlaceholder(),
    Object? ticks = const $CopyWithPlaceholder(),
  }) {
    return Sec63Values(
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as Map<String, String>,
      ticks: ticks == const $CopyWithPlaceholder()
          ? _value.ticks
          // ignore: cast_nullable_to_non_nullable
          : ticks as Map<String, List<String>>,
    );
  }
}

extension $Sec63ValuesCopyWith on Sec63Values {
  /// Returns a callable class that can be used as follows: `instanceOfSec63Values.copyWith(...)` or like so:`instanceOfSec63Values.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$Sec63ValuesCWProxy get copyWith => _$Sec63ValuesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Sec63Values _$Sec63ValuesFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Sec63Values', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['text', 'ticks']);
  final val = Sec63Values(
    text: $checkedConvert('text', (v) => Map<String, String>.from(v as Map)),
    ticks: $checkedConvert(
      'ticks',
      (v) => (v as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$Sec63ValuesToJson(Sec63Values instance) =>
    <String, dynamic>{'text': instance.text, 'ticks': instance.ticks};
