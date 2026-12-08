//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'resilience_scan.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResilienceScan {
  /// Returns a new [ResilienceScan] instance.
  ResilienceScan({
    required this.id,

    required this.kind,

    required this.trigger,

    required this.startedAt,

    required this.finishedAt,

    required this.objects,

    required this.healthy,

    required this.unavailable,

    required this.missing,

    required this.corrupt,

    required this.changed,

    required this.durationMs,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final ResilienceScanKindEnum kind;

  @JsonKey(name: r'trigger', required: true, includeIfNull: false)
  final ResilienceScanTriggerEnum trigger;

  @JsonKey(name: r'startedAt', required: true, includeIfNull: false)
  final DateTime startedAt;

  @JsonKey(name: r'finishedAt', required: true, includeIfNull: false)
  final DateTime finishedAt;

  @JsonKey(name: r'objects', required: true, includeIfNull: false)
  final int objects;

  @JsonKey(name: r'healthy', required: true, includeIfNull: false)
  final int healthy;

  @JsonKey(name: r'unavailable', required: true, includeIfNull: false)
  final int unavailable;

  @JsonKey(name: r'missing', required: true, includeIfNull: false)
  final int missing;

  @JsonKey(name: r'corrupt', required: true, includeIfNull: false)
  final int corrupt;

  @JsonKey(name: r'changed', required: true, includeIfNull: false)
  final int changed;

  @JsonKey(name: r'durationMs', required: true, includeIfNull: false)
  final int durationMs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResilienceScan &&
          other.id == id &&
          other.kind == kind &&
          other.trigger == trigger &&
          other.startedAt == startedAt &&
          other.finishedAt == finishedAt &&
          other.objects == objects &&
          other.healthy == healthy &&
          other.unavailable == unavailable &&
          other.missing == missing &&
          other.corrupt == corrupt &&
          other.changed == changed &&
          other.durationMs == durationMs;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      trigger.hashCode +
      startedAt.hashCode +
      finishedAt.hashCode +
      objects.hashCode +
      healthy.hashCode +
      unavailable.hashCode +
      missing.hashCode +
      corrupt.hashCode +
      changed.hashCode +
      durationMs.hashCode;

  factory ResilienceScan.fromJson(Map<String, dynamic> json) =>
      _$ResilienceScanFromJson(json);

  Map<String, dynamic> toJson() => _$ResilienceScanToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ResilienceScanKindEnum {
  @JsonValue(r'AVAILABILITY')
  AVAILABILITY(r'AVAILABILITY'),
  @JsonValue(r'INTEGRITY')
  INTEGRITY(r'INTEGRITY');

  const ResilienceScanKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ResilienceScanTriggerEnum {
  @JsonValue(r'SCHEDULED')
  SCHEDULED(r'SCHEDULED'),
  @JsonValue(r'MANUAL')
  MANUAL(r'MANUAL'),
  @JsonValue(r'RECOVERY')
  RECOVERY(r'RECOVERY'),
  @JsonValue(r'INGEST')
  INGEST(r'INGEST'),
  @JsonValue(r'ON_ACCESS')
  ON_ACCESS(r'ON_ACCESS');

  const ResilienceScanTriggerEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
