//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anchor_ots.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnchorOts {
  /// Returns a new [AnchorOts] instance.
  AnchorOts({required this.bitcoinHeight, required this.checkedAt});

  /// Bitcoin block height read from the upgraded receipt; null while only the calendar has it. LawVault does not check it against a block header: `ots verify` does.
  @JsonKey(name: r'bitcoinHeight', required: true, includeIfNull: true)
  final int? bitcoinHeight;

  /// Last time the calendars were asked.
  @JsonKey(name: r'checkedAt', required: true, includeIfNull: true)
  final DateTime? checkedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnchorOts &&
          other.bitcoinHeight == bitcoinHeight &&
          other.checkedAt == checkedAt;

  @override
  int get hashCode =>
      (bitcoinHeight == null ? 0 : bitcoinHeight.hashCode) +
      (checkedAt == null ? 0 : checkedAt.hashCode);

  factory AnchorOts.fromJson(Map<String, dynamic> json) =>
      _$AnchorOtsFromJson(json);

  Map<String, dynamic> toJson() => _$AnchorOtsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
