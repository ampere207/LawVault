// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insider_run_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InsiderRunResultCWProxy {
  InsiderRunResult from(String from);

  InsiderRunResult to(String to);

  InsiderRunResult scored(int scored);

  InsiderRunResult flagged(int flagged);

  InsiderRunResult alertsRaised(int alertsRaised);

  InsiderRunResult denyBursts(int denyBursts);

  InsiderRunResult engine(String engine);

  InsiderRunResult modelVersion(String modelVersion);

  InsiderRunResult threshold(num threshold);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InsiderRunResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InsiderRunResult(...).copyWith(id: 12, name: "My name")
  /// ````
  InsiderRunResult call({
    String from,
    String to,
    int scored,
    int flagged,
    int alertsRaised,
    int denyBursts,
    String engine,
    String modelVersion,
    num threshold,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfInsiderRunResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfInsiderRunResult.copyWith.fieldName(...)`
class _$InsiderRunResultCWProxyImpl implements _$InsiderRunResultCWProxy {
  const _$InsiderRunResultCWProxyImpl(this._value);

  final InsiderRunResult _value;

  @override
  InsiderRunResult from(String from) => this(from: from);

  @override
  InsiderRunResult to(String to) => this(to: to);

  @override
  InsiderRunResult scored(int scored) => this(scored: scored);

  @override
  InsiderRunResult flagged(int flagged) => this(flagged: flagged);

  @override
  InsiderRunResult alertsRaised(int alertsRaised) =>
      this(alertsRaised: alertsRaised);

  @override
  InsiderRunResult denyBursts(int denyBursts) => this(denyBursts: denyBursts);

  @override
  InsiderRunResult engine(String engine) => this(engine: engine);

  @override
  InsiderRunResult modelVersion(String modelVersion) =>
      this(modelVersion: modelVersion);

  @override
  InsiderRunResult threshold(num threshold) => this(threshold: threshold);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InsiderRunResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InsiderRunResult(...).copyWith(id: 12, name: "My name")
  /// ````
  InsiderRunResult call({
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
    Object? scored = const $CopyWithPlaceholder(),
    Object? flagged = const $CopyWithPlaceholder(),
    Object? alertsRaised = const $CopyWithPlaceholder(),
    Object? denyBursts = const $CopyWithPlaceholder(),
    Object? engine = const $CopyWithPlaceholder(),
    Object? modelVersion = const $CopyWithPlaceholder(),
    Object? threshold = const $CopyWithPlaceholder(),
  }) {
    return InsiderRunResult(
      from: from == const $CopyWithPlaceholder()
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as String,
      to: to == const $CopyWithPlaceholder()
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as String,
      scored: scored == const $CopyWithPlaceholder()
          ? _value.scored
          // ignore: cast_nullable_to_non_nullable
          : scored as int,
      flagged: flagged == const $CopyWithPlaceholder()
          ? _value.flagged
          // ignore: cast_nullable_to_non_nullable
          : flagged as int,
      alertsRaised: alertsRaised == const $CopyWithPlaceholder()
          ? _value.alertsRaised
          // ignore: cast_nullable_to_non_nullable
          : alertsRaised as int,
      denyBursts: denyBursts == const $CopyWithPlaceholder()
          ? _value.denyBursts
          // ignore: cast_nullable_to_non_nullable
          : denyBursts as int,
      engine: engine == const $CopyWithPlaceholder()
          ? _value.engine
          // ignore: cast_nullable_to_non_nullable
          : engine as String,
      modelVersion: modelVersion == const $CopyWithPlaceholder()
          ? _value.modelVersion
          // ignore: cast_nullable_to_non_nullable
          : modelVersion as String,
      threshold: threshold == const $CopyWithPlaceholder()
          ? _value.threshold
          // ignore: cast_nullable_to_non_nullable
          : threshold as num,
    );
  }
}

extension $InsiderRunResultCopyWith on InsiderRunResult {
  /// Returns a callable class that can be used as follows: `instanceOfInsiderRunResult.copyWith(...)` or like so:`instanceOfInsiderRunResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InsiderRunResultCWProxy get copyWith => _$InsiderRunResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InsiderRunResult _$InsiderRunResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InsiderRunResult', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'from',
          'to',
          'scored',
          'flagged',
          'alertsRaised',
          'denyBursts',
          'engine',
          'modelVersion',
          'threshold',
        ],
      );
      final val = InsiderRunResult(
        from: $checkedConvert('from', (v) => v as String),
        to: $checkedConvert('to', (v) => v as String),
        scored: $checkedConvert('scored', (v) => (v as num).toInt()),
        flagged: $checkedConvert('flagged', (v) => (v as num).toInt()),
        alertsRaised: $checkedConvert(
          'alertsRaised',
          (v) => (v as num).toInt(),
        ),
        denyBursts: $checkedConvert('denyBursts', (v) => (v as num).toInt()),
        engine: $checkedConvert('engine', (v) => v as String),
        modelVersion: $checkedConvert('modelVersion', (v) => v as String),
        threshold: $checkedConvert('threshold', (v) => v as num),
      );
      return val;
    });

Map<String, dynamic> _$InsiderRunResultToJson(InsiderRunResult instance) =>
    <String, dynamic>{
      'from': instance.from,
      'to': instance.to,
      'scored': instance.scored,
      'flagged': instance.flagged,
      'alertsRaised': instance.alertsRaised,
      'denyBursts': instance.denyBursts,
      'engine': instance.engine,
      'modelVersion': instance.modelVersion,
      'threshold': instance.threshold,
    };
