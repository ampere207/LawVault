//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/custody_timeline.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyResult {
  /// Returns a new [CustodyResult] instance.
  CustodyResult({required this.outcome, required this.timeline});

  /// QUEUED: the ledger was unreachable; the step is kept and retried, not yet in effect.
  @JsonKey(name: r'outcome', required: true, includeIfNull: false)
  final CustodyResultOutcomeEnum outcome;

  @JsonKey(name: r'timeline', required: true, includeIfNull: false)
  final CustodyTimeline timeline;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyResult &&
          other.outcome == outcome &&
          other.timeline == timeline;

  @override
  int get hashCode => outcome.hashCode + timeline.hashCode;

  factory CustodyResult.fromJson(Map<String, dynamic> json) =>
      _$CustodyResultFromJson(json);

  Map<String, dynamic> toJson() => _$CustodyResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// QUEUED: the ledger was unreachable; the step is kept and retried, not yet in effect.
enum CustodyResultOutcomeEnum {
  @JsonValue(r'COMMITTED')
  COMMITTED(r'COMMITTED'),
  @JsonValue(r'QUEUED')
  QUEUED(r'QUEUED');

  const CustodyResultOutcomeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
