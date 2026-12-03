//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'queued_ledger_op.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class QueuedLedgerOp {
  /// Returns a new [QueuedLedgerOp] instance.
  QueuedLedgerOp({
    required this.id,

    required this.fn,

    required this.state,

    required this.attempts,

    required this.lastError,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'fn', required: true, includeIfNull: false)
  final String fn;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final QueuedLedgerOpStateEnum state;

  @JsonKey(name: r'attempts', required: true, includeIfNull: false)
  final int attempts;

  @JsonKey(name: r'lastError', required: true, includeIfNull: true)
  final String? lastError;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QueuedLedgerOp &&
          other.id == id &&
          other.fn == fn &&
          other.state == state &&
          other.attempts == attempts &&
          other.lastError == lastError &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      fn.hashCode +
      state.hashCode +
      attempts.hashCode +
      (lastError == null ? 0 : lastError.hashCode) +
      createdAt.hashCode;

  factory QueuedLedgerOp.fromJson(Map<String, dynamic> json) =>
      _$QueuedLedgerOpFromJson(json);

  Map<String, dynamic> toJson() => _$QueuedLedgerOpToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum QueuedLedgerOpStateEnum {
  @JsonValue(r'PENDING')
  PENDING(r'PENDING'),
  @JsonValue(r'FAILED')
  FAILED(r'FAILED');

  const QueuedLedgerOpStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
