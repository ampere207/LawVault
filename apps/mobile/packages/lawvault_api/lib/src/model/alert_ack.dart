//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'alert_ack.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AlertAck {
  /// Returns a new [AlertAck] instance.
  AlertAck({this.note});

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AlertAck && other.note == note;

  @override
  int get hashCode => note.hashCode;

  factory AlertAck.fromJson(Map<String, dynamic> json) =>
      _$AlertAckFromJson(json);

  Map<String, dynamic> toJson() => _$AlertAckToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
