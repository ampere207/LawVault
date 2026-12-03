// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analysis_job.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnalysisJobCWProxy {
  AnalysisJob id(String id);

  AnalysisJob pipeline(String pipeline);

  AnalysisJob status(AnalysisStatus status);

  AnalysisJob attempts(int attempts);

  AnalysisJob error(String? error);

  AnalysisJob createdAt(DateTime createdAt);

  AnalysisJob startedAt(DateTime? startedAt);

  AnalysisJob finishedAt(DateTime? finishedAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalysisJob(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalysisJob(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalysisJob call({
    String id,
    String pipeline,
    AnalysisStatus status,
    int attempts,
    String? error,
    DateTime createdAt,
    DateTime? startedAt,
    DateTime? finishedAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnalysisJob.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnalysisJob.copyWith.fieldName(...)`
class _$AnalysisJobCWProxyImpl implements _$AnalysisJobCWProxy {
  const _$AnalysisJobCWProxyImpl(this._value);

  final AnalysisJob _value;

  @override
  AnalysisJob id(String id) => this(id: id);

  @override
  AnalysisJob pipeline(String pipeline) => this(pipeline: pipeline);

  @override
  AnalysisJob status(AnalysisStatus status) => this(status: status);

  @override
  AnalysisJob attempts(int attempts) => this(attempts: attempts);

  @override
  AnalysisJob error(String? error) => this(error: error);

  @override
  AnalysisJob createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  AnalysisJob startedAt(DateTime? startedAt) => this(startedAt: startedAt);

  @override
  AnalysisJob finishedAt(DateTime? finishedAt) => this(finishedAt: finishedAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalysisJob(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalysisJob(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalysisJob call({
    Object? id = const $CopyWithPlaceholder(),
    Object? pipeline = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? attempts = const $CopyWithPlaceholder(),
    Object? error = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? startedAt = const $CopyWithPlaceholder(),
    Object? finishedAt = const $CopyWithPlaceholder(),
  }) {
    return AnalysisJob(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      pipeline: pipeline == const $CopyWithPlaceholder()
          ? _value.pipeline
          // ignore: cast_nullable_to_non_nullable
          : pipeline as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AnalysisStatus,
      attempts: attempts == const $CopyWithPlaceholder()
          ? _value.attempts
          // ignore: cast_nullable_to_non_nullable
          : attempts as int,
      error: error == const $CopyWithPlaceholder()
          ? _value.error
          // ignore: cast_nullable_to_non_nullable
          : error as String?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      startedAt: startedAt == const $CopyWithPlaceholder()
          ? _value.startedAt
          // ignore: cast_nullable_to_non_nullable
          : startedAt as DateTime?,
      finishedAt: finishedAt == const $CopyWithPlaceholder()
          ? _value.finishedAt
          // ignore: cast_nullable_to_non_nullable
          : finishedAt as DateTime?,
    );
  }
}

extension $AnalysisJobCopyWith on AnalysisJob {
  /// Returns a callable class that can be used as follows: `instanceOfAnalysisJob.copyWith(...)` or like so:`instanceOfAnalysisJob.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnalysisJobCWProxy get copyWith => _$AnalysisJobCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalysisJob _$AnalysisJobFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnalysisJob', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'pipeline',
          'status',
          'attempts',
          'error',
          'createdAt',
          'startedAt',
          'finishedAt',
        ],
      );
      final val = AnalysisJob(
        id: $checkedConvert('id', (v) => v as String),
        pipeline: $checkedConvert('pipeline', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$AnalysisStatusEnumMap, v),
        ),
        attempts: $checkedConvert('attempts', (v) => (v as num).toInt()),
        error: $checkedConvert('error', (v) => v as String?),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        startedAt: $checkedConvert(
          'startedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        finishedAt: $checkedConvert(
          'finishedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AnalysisJobToJson(AnalysisJob instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pipeline': instance.pipeline,
      'status': _$AnalysisStatusEnumMap[instance.status]!,
      'attempts': instance.attempts,
      'error': instance.error,
      'createdAt': instance.createdAt.toIso8601String(),
      'startedAt': instance.startedAt?.toIso8601String(),
      'finishedAt': instance.finishedAt?.toIso8601String(),
    };

const _$AnalysisStatusEnumMap = {
  AnalysisStatus.QUEUED: 'QUEUED',
  AnalysisStatus.RUNNING: 'RUNNING',
  AnalysisStatus.SUCCEEDED: 'SUCCEEDED',
  AnalysisStatus.FAILED: 'FAILED',
  AnalysisStatus.SKIPPED_UNSUPPORTED: 'SKIPPED_UNSUPPORTED',
};
