// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger_status.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LedgerStatusCWProxy {
  LedgerStatus mode(LedgerStatusModeEnum mode);

  LedgerStatus state(LedgerStatusStateEnum state);

  LedgerStatus channel(String channel);

  LedgerStatus checkedAt(DateTime checkedAt);

  LedgerStatus pendingSubmissions(int pendingSubmissions);

  LedgerStatus failedSubmissions(int failedSubmissions);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LedgerStatus(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LedgerStatus(...).copyWith(id: 12, name: "My name")
  /// ````
  LedgerStatus call({
    LedgerStatusModeEnum mode,
    LedgerStatusStateEnum state,
    String channel,
    DateTime checkedAt,
    int pendingSubmissions,
    int failedSubmissions,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLedgerStatus.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLedgerStatus.copyWith.fieldName(...)`
class _$LedgerStatusCWProxyImpl implements _$LedgerStatusCWProxy {
  const _$LedgerStatusCWProxyImpl(this._value);

  final LedgerStatus _value;

  @override
  LedgerStatus mode(LedgerStatusModeEnum mode) => this(mode: mode);

  @override
  LedgerStatus state(LedgerStatusStateEnum state) => this(state: state);

  @override
  LedgerStatus channel(String channel) => this(channel: channel);

  @override
  LedgerStatus checkedAt(DateTime checkedAt) => this(checkedAt: checkedAt);

  @override
  LedgerStatus pendingSubmissions(int pendingSubmissions) =>
      this(pendingSubmissions: pendingSubmissions);

  @override
  LedgerStatus failedSubmissions(int failedSubmissions) =>
      this(failedSubmissions: failedSubmissions);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LedgerStatus(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LedgerStatus(...).copyWith(id: 12, name: "My name")
  /// ````
  LedgerStatus call({
    Object? mode = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? channel = const $CopyWithPlaceholder(),
    Object? checkedAt = const $CopyWithPlaceholder(),
    Object? pendingSubmissions = const $CopyWithPlaceholder(),
    Object? failedSubmissions = const $CopyWithPlaceholder(),
  }) {
    return LedgerStatus(
      mode: mode == const $CopyWithPlaceholder()
          ? _value.mode
          // ignore: cast_nullable_to_non_nullable
          : mode as LedgerStatusModeEnum,
      state: state == const $CopyWithPlaceholder()
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as LedgerStatusStateEnum,
      channel: channel == const $CopyWithPlaceholder()
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as String,
      checkedAt: checkedAt == const $CopyWithPlaceholder()
          ? _value.checkedAt
          // ignore: cast_nullable_to_non_nullable
          : checkedAt as DateTime,
      pendingSubmissions: pendingSubmissions == const $CopyWithPlaceholder()
          ? _value.pendingSubmissions
          // ignore: cast_nullable_to_non_nullable
          : pendingSubmissions as int,
      failedSubmissions: failedSubmissions == const $CopyWithPlaceholder()
          ? _value.failedSubmissions
          // ignore: cast_nullable_to_non_nullable
          : failedSubmissions as int,
    );
  }
}

extension $LedgerStatusCopyWith on LedgerStatus {
  /// Returns a callable class that can be used as follows: `instanceOfLedgerStatus.copyWith(...)` or like so:`instanceOfLedgerStatus.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LedgerStatusCWProxy get copyWith => _$LedgerStatusCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LedgerStatus _$LedgerStatusFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LedgerStatus', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'mode',
          'state',
          'channel',
          'checkedAt',
          'pendingSubmissions',
          'failedSubmissions',
        ],
      );
      final val = LedgerStatus(
        mode: $checkedConvert(
          'mode',
          (v) => $enumDecode(_$LedgerStatusModeEnumEnumMap, v),
        ),
        state: $checkedConvert(
          'state',
          (v) => $enumDecode(_$LedgerStatusStateEnumEnumMap, v),
        ),
        channel: $checkedConvert('channel', (v) => v as String),
        checkedAt: $checkedConvert(
          'checkedAt',
          (v) => DateTime.parse(v as String),
        ),
        pendingSubmissions: $checkedConvert(
          'pendingSubmissions',
          (v) => (v as num).toInt(),
        ),
        failedSubmissions: $checkedConvert(
          'failedSubmissions',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LedgerStatusToJson(LedgerStatus instance) =>
    <String, dynamic>{
      'mode': _$LedgerStatusModeEnumEnumMap[instance.mode]!,
      'state': _$LedgerStatusStateEnumEnumMap[instance.state]!,
      'channel': instance.channel,
      'checkedAt': instance.checkedAt.toIso8601String(),
      'pendingSubmissions': instance.pendingSubmissions,
      'failedSubmissions': instance.failedSubmissions,
    };

const _$LedgerStatusModeEnumEnumMap = {
  LedgerStatusModeEnum.fabric: 'fabric',
  LedgerStatusModeEnum.mock: 'mock',
};

const _$LedgerStatusStateEnumEnumMap = {
  LedgerStatusStateEnum.CONNECTED: 'CONNECTED',
  LedgerStatusStateEnum.UNAVAILABLE: 'UNAVAILABLE',
};
