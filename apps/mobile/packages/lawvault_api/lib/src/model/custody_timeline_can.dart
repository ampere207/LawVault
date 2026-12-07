//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_timeline_can.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyTimelineCan {
  /// Returns a new [CustodyTimelineCan] instance.
  CustodyTimelineCan({
    required this.initiateTransfer,

    required this.accept,

    required this.reject,

    required this.cancel,

    required this.setLegalHold,

    required this.releaseLegalHold,

    required this.dispose,
  });

  @JsonKey(name: r'initiateTransfer', required: true, includeIfNull: false)
  final bool initiateTransfer;

  @JsonKey(name: r'accept', required: true, includeIfNull: false)
  final bool accept;

  @JsonKey(name: r'reject', required: true, includeIfNull: false)
  final bool reject;

  @JsonKey(name: r'cancel', required: true, includeIfNull: false)
  final bool cancel;

  @JsonKey(name: r'setLegalHold', required: true, includeIfNull: false)
  final bool setLegalHold;

  @JsonKey(name: r'releaseLegalHold', required: true, includeIfNull: false)
  final bool releaseLegalHold;

  @JsonKey(name: r'dispose', required: true, includeIfNull: false)
  final bool dispose;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyTimelineCan &&
          other.initiateTransfer == initiateTransfer &&
          other.accept == accept &&
          other.reject == reject &&
          other.cancel == cancel &&
          other.setLegalHold == setLegalHold &&
          other.releaseLegalHold == releaseLegalHold &&
          other.dispose == dispose;

  @override
  int get hashCode =>
      initiateTransfer.hashCode +
      accept.hashCode +
      reject.hashCode +
      cancel.hashCode +
      setLegalHold.hashCode +
      releaseLegalHold.hashCode +
      dispose.hashCode;

  factory CustodyTimelineCan.fromJson(Map<String, dynamic> json) =>
      _$CustodyTimelineCanFromJson(json);

  Map<String, dynamic> toJson() => _$CustodyTimelineCanToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
