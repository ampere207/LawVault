//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'time_claim.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TimeClaim {
  /// Returns a new [TimeClaim] instance.
  TimeClaim({
    required this.value,

    required this.source_,

    required this.uncertaintySec,
  });

  @JsonKey(name: r'value', required: true, includeIfNull: false)
  final DateTime value;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final TimeClaimSource_Enum source_;

  @JsonKey(name: r'uncertaintySec', required: true, includeIfNull: true)
  final int? uncertaintySec;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeClaim &&
          other.value == value &&
          other.source_ == source_ &&
          other.uncertaintySec == uncertaintySec;

  @override
  int get hashCode =>
      value.hashCode +
      source_.hashCode +
      (uncertaintySec == null ? 0 : uncertaintySec.hashCode);

  factory TimeClaim.fromJson(Map<String, dynamic> json) =>
      _$TimeClaimFromJson(json);

  Map<String, dynamic> toJson() => _$TimeClaimToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum TimeClaimSource_Enum {
  @JsonValue(r'DEVICE')
  DEVICE(r'DEVICE'),
  @JsonValue(r'SERVER')
  SERVER(r'SERVER'),
  @JsonValue(r'TSA')
  TSA(r'TSA'),
  @JsonValue(r'LEDGER')
  LEDGER(r'LEDGER'),
  @JsonValue(r'EXIF')
  EXIF(r'EXIF'),
  @JsonValue(r'MANUAL')
  MANUAL(r'MANUAL'),
  @JsonValue(r'EXTERNAL')
  EXTERNAL(r'EXTERNAL');

  const TimeClaimSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
