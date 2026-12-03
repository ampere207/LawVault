//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'integrity_check.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class IntegrityCheck {
  /// Returns a new [IntegrityCheck] instance.
  IntegrityCheck({
    required this.id,

    required this.backend,

    required this.trigger,

    required this.result,

    required this.scope,

    required this.detail,

    required this.durationMs,

    required this.checkedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'backend', required: true, includeIfNull: true)
  final IntegrityCheckBackendEnum? backend;

  @JsonKey(name: r'trigger', required: true, includeIfNull: false)
  final IntegrityCheckTriggerEnum trigger;

  @JsonKey(name: r'result', required: true, includeIfNull: false)
  final IntegrityCheckResultEnum result;

  @JsonKey(name: r'scope', required: true, includeIfNull: false)
  final IntegrityCheckScopeEnum scope;

  @JsonKey(name: r'detail', required: true, includeIfNull: true)
  final String? detail;

  @JsonKey(name: r'durationMs', required: true, includeIfNull: false)
  final int durationMs;

  @JsonKey(name: r'checkedAt', required: true, includeIfNull: false)
  final DateTime checkedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IntegrityCheck &&
          other.id == id &&
          other.backend == backend &&
          other.trigger == trigger &&
          other.result == result &&
          other.scope == scope &&
          other.detail == detail &&
          other.durationMs == durationMs &&
          other.checkedAt == checkedAt;

  @override
  int get hashCode =>
      id.hashCode +
      (backend == null ? 0 : backend.hashCode) +
      trigger.hashCode +
      result.hashCode +
      scope.hashCode +
      (detail == null ? 0 : detail.hashCode) +
      durationMs.hashCode +
      checkedAt.hashCode;

  factory IntegrityCheck.fromJson(Map<String, dynamic> json) =>
      _$IntegrityCheckFromJson(json);

  Map<String, dynamic> toJson() => _$IntegrityCheckToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum IntegrityCheckBackendEnum {
  @JsonValue(r'IPFS')
  IPFS(r'IPFS'),
  @JsonValue(r'S3')
  S3(r'S3'),
  @JsonValue(r'LOCAL')
  LOCAL(r'LOCAL');

  const IntegrityCheckBackendEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum IntegrityCheckTriggerEnum {
  @JsonValue(r'INGEST')
  INGEST(r'INGEST'),
  @JsonValue(r'ON_ACCESS')
  ON_ACCESS(r'ON_ACCESS'),
  @JsonValue(r'SCHEDULED')
  SCHEDULED(r'SCHEDULED'),
  @JsonValue(r'MANUAL')
  MANUAL(r'MANUAL'),
  @JsonValue(r'RECOVERY')
  RECOVERY(r'RECOVERY');

  const IntegrityCheckTriggerEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum IntegrityCheckResultEnum {
  @JsonValue(r'PASS')
  PASS(r'PASS'),
  @JsonValue(r'FAIL')
  FAIL(r'FAIL'),
  @JsonValue(r'UNAVAILABLE')
  UNAVAILABLE(r'UNAVAILABLE');

  const IntegrityCheckResultEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum IntegrityCheckScopeEnum {
  @JsonValue(r'PLAINTEXT')
  PLAINTEXT(r'PLAINTEXT'),
  @JsonValue(r'CIPHERTEXT')
  CIPHERTEXT(r'CIPHERTEXT');

  const IntegrityCheckScopeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
