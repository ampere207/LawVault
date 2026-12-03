//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_timeline_pending.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyTimelinePending {
  /// Returns a new [CustodyTimelinePending] instance.
  CustodyTimelinePending({
    required this.seq,

    required this.kind,

    required this.toOrg,

    required this.toUser,
  });

  @JsonKey(name: r'seq', required: true, includeIfNull: false)
  final int seq;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final CustodyTimelinePendingKindEnum kind;

  @JsonKey(name: r'toOrg', required: true, includeIfNull: false)
  final OrgCode toOrg;

  @JsonKey(name: r'toUser', required: true, includeIfNull: true)
  final PersonRef? toUser;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyTimelinePending &&
          other.seq == seq &&
          other.kind == kind &&
          other.toOrg == toOrg &&
          other.toUser == toUser;

  @override
  int get hashCode =>
      seq.hashCode +
      kind.hashCode +
      toOrg.hashCode +
      (toUser == null ? 0 : toUser.hashCode);

  factory CustodyTimelinePending.fromJson(Map<String, dynamic> json) =>
      _$CustodyTimelinePendingFromJson(json);

  Map<String, dynamic> toJson() => _$CustodyTimelinePendingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CustodyTimelinePendingKindEnum {
  @JsonValue(r'TRANSFER')
  TRANSFER(r'TRANSFER'),
  @JsonValue(r'COURT')
  COURT(r'COURT');

  const CustodyTimelinePendingKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
