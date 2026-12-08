//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anchor_leaf_fields.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnchorLeafFields {
  /// Returns a new [AnchorLeafFields] instance.
  AnchorLeafFields({
    required this.txId,

    required this.blockNumber,

    required this.eventType,

    required this.evidenceId,

    required this.seq,

    this.sha256,
  });

  @JsonKey(name: r'txId', required: true, includeIfNull: false)
  final String txId;

  @JsonKey(name: r'blockNumber', required: true, includeIfNull: true)
  final int? blockNumber;

  @JsonKey(name: r'eventType', required: true, includeIfNull: false)
  final String eventType;

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'seq', required: true, includeIfNull: false)
  final int seq;

  @JsonKey(name: r'sha256', required: false, includeIfNull: false)
  final String? sha256;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnchorLeafFields &&
          other.txId == txId &&
          other.blockNumber == blockNumber &&
          other.eventType == eventType &&
          other.evidenceId == evidenceId &&
          other.seq == seq &&
          other.sha256 == sha256;

  @override
  int get hashCode =>
      txId.hashCode +
      (blockNumber == null ? 0 : blockNumber.hashCode) +
      eventType.hashCode +
      evidenceId.hashCode +
      seq.hashCode +
      sha256.hashCode;

  factory AnchorLeafFields.fromJson(Map<String, dynamic> json) =>
      _$AnchorLeafFieldsFromJson(json);

  Map<String, dynamic> toJson() => _$AnchorLeafFieldsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
