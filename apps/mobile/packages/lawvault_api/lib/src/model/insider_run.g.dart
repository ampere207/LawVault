// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insider_run.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InsiderRunCWProxy {
  InsiderRun days(int? days);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InsiderRun(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InsiderRun(...).copyWith(id: 12, name: "My name")
  /// ````
  InsiderRun call({int? days});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfInsiderRun.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfInsiderRun.copyWith.fieldName(...)`
class _$InsiderRunCWProxyImpl implements _$InsiderRunCWProxy {
  const _$InsiderRunCWProxyImpl(this._value);

  final InsiderRun _value;

  @override
  InsiderRun days(int? days) => this(days: days);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InsiderRun(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InsiderRun(...).copyWith(id: 12, name: "My name")
  /// ````
  InsiderRun call({Object? days = const $CopyWithPlaceholder()}) {
    return InsiderRun(
      days: days == const $CopyWithPlaceholder()
          ? _value.days
          // ignore: cast_nullable_to_non_nullable
          : days as int?,
    );
  }
}

extension $InsiderRunCopyWith on InsiderRun {
  /// Returns a callable class that can be used as follows: `instanceOfInsiderRun.copyWith(...)` or like so:`instanceOfInsiderRun.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InsiderRunCWProxy get copyWith => _$InsiderRunCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InsiderRun _$InsiderRunFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InsiderRun', json, ($checkedConvert) {
      final val = InsiderRun(
        days: $checkedConvert('days', (v) => (v as num?)?.toInt() ?? 1),
      );
      return val;
    });

Map<String, dynamic> _$InsiderRunToJson(InsiderRun instance) =>
    <String, dynamic>{'days': ?instance.days};
