// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'queued_ledger_op.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QueuedLedgerOpCWProxy {
  QueuedLedgerOp id(String id);

  QueuedLedgerOp fn(String fn);

  QueuedLedgerOp state(QueuedLedgerOpStateEnum state);

  QueuedLedgerOp attempts(int attempts);

  QueuedLedgerOp lastError(String? lastError);

  QueuedLedgerOp createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QueuedLedgerOp(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QueuedLedgerOp(...).copyWith(id: 12, name: "My name")
  /// ````
  QueuedLedgerOp call({
    String id,
    String fn,
    QueuedLedgerOpStateEnum state,
    int attempts,
    String? lastError,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQueuedLedgerOp.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQueuedLedgerOp.copyWith.fieldName(...)`
class _$QueuedLedgerOpCWProxyImpl implements _$QueuedLedgerOpCWProxy {
  const _$QueuedLedgerOpCWProxyImpl(this._value);

  final QueuedLedgerOp _value;

  @override
  QueuedLedgerOp id(String id) => this(id: id);

  @override
  QueuedLedgerOp fn(String fn) => this(fn: fn);

  @override
  QueuedLedgerOp state(QueuedLedgerOpStateEnum state) => this(state: state);

  @override
  QueuedLedgerOp attempts(int attempts) => this(attempts: attempts);

  @override
  QueuedLedgerOp lastError(String? lastError) => this(lastError: lastError);

  @override
  QueuedLedgerOp createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QueuedLedgerOp(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QueuedLedgerOp(...).copyWith(id: 12, name: "My name")
  /// ````
  QueuedLedgerOp call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fn = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? attempts = const $CopyWithPlaceholder(),
    Object? lastError = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return QueuedLedgerOp(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fn: fn == const $CopyWithPlaceholder()
          ? _value.fn
          // ignore: cast_nullable_to_non_nullable
          : fn as String,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as QueuedLedgerOpStateEnum,
      attempts: attempts == const $CopyWithPlaceholder()
          ? _value.attempts
          // ignore: cast_nullable_to_non_nullable
          : attempts as int,
      lastError: lastError == const $CopyWithPlaceholder()
          ? _value.lastError
          // ignore: cast_nullable_to_non_nullable
          : lastError as String?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $QueuedLedgerOpCopyWith on QueuedLedgerOp {
  /// Returns a callable class that can be used as follows: `instanceOfQueuedLedgerOp.copyWith(...)` or like so:`instanceOfQueuedLedgerOp.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QueuedLedgerOpCWProxy get copyWith => _$QueuedLedgerOpCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QueuedLedgerOp _$QueuedLedgerOpFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QueuedLedgerOp', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fn',
          'state',
          'attempts',
          'lastError',
          'createdAt',
        ],
      );
      final val = QueuedLedgerOp(
        id: $checkedConvert('id', (v) => v as String),
        fn: $checkedConvert('fn', (v) => v as String),
        state: $checkedConvert(
          'state',
          (v) => $enumDecode(_$QueuedLedgerOpStateEnumEnumMap, v),
        ),
        attempts: $checkedConvert('attempts', (v) => (v as num).toInt()),
        lastError: $checkedConvert('lastError', (v) => v as String?),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$QueuedLedgerOpToJson(QueuedLedgerOp instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fn': instance.fn,
      'state': _$QueuedLedgerOpStateEnumEnumMap[instance.state]!,
      'attempts': instance.attempts,
      'lastError': instance.lastError,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$QueuedLedgerOpStateEnumEnumMap = {
  QueuedLedgerOpStateEnum.PENDING: 'PENDING',
  QueuedLedgerOpStateEnum.FAILED: 'FAILED',
};
