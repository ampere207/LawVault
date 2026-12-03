//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ledger_status.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LedgerStatus {
  /// Returns a new [LedgerStatus] instance.
  LedgerStatus({
    required this.mode,

    required this.state,

    required this.channel,

    required this.checkedAt,

    required this.pendingSubmissions,

    required this.failedSubmissions,
  });

  /// mock is for tests and offline development only.
  @JsonKey(name: r'mode', required: true, includeIfNull: false)
  final LedgerStatusModeEnum mode;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final LedgerStatusStateEnum state;

  @JsonKey(name: r'channel', required: true, includeIfNull: false)
  final String channel;

  @JsonKey(name: r'checkedAt', required: true, includeIfNull: false)
  final DateTime checkedAt;

  /// Outbox rows waiting to be recorded on the ledger.
  @JsonKey(name: r'pendingSubmissions', required: true, includeIfNull: false)
  final int pendingSubmissions;

  /// Outbox rows the ledger refused (need attention).
  @JsonKey(name: r'failedSubmissions', required: true, includeIfNull: false)
  final int failedSubmissions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerStatus &&
          other.mode == mode &&
          other.state == state &&
          other.channel == channel &&
          other.checkedAt == checkedAt &&
          other.pendingSubmissions == pendingSubmissions &&
          other.failedSubmissions == failedSubmissions;

  @override
  int get hashCode =>
      mode.hashCode +
      state.hashCode +
      channel.hashCode +
      checkedAt.hashCode +
      pendingSubmissions.hashCode +
      failedSubmissions.hashCode;

  factory LedgerStatus.fromJson(Map<String, dynamic> json) =>
      _$LedgerStatusFromJson(json);

  Map<String, dynamic> toJson() => _$LedgerStatusToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// mock is for tests and offline development only.
enum LedgerStatusModeEnum {
  @JsonValue(r'fabric')
  fabric(r'fabric'),
  @JsonValue(r'mock')
  mock(r'mock');

  const LedgerStatusModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum LedgerStatusStateEnum {
  @JsonValue(r'CONNECTED')
  CONNECTED(r'CONNECTED'),
  @JsonValue(r'UNAVAILABLE')
  UNAVAILABLE(r'UNAVAILABLE');

  const LedgerStatusStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
