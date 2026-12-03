//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/custody_inbox_item.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'custody_inbox.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustodyInbox {
  /// Returns a new [CustodyInbox] instance.
  CustodyInbox({required this.incoming, required this.holding});

  /// Pending steps addressed to the caller (or their org).
  @JsonKey(name: r'incoming', required: true, includeIfNull: false)
  final List<CustodyInboxItem> incoming;

  /// Items the caller currently holds.
  @JsonKey(name: r'holding', required: true, includeIfNull: false)
  final List<CustodyInboxItem> holding;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustodyInbox &&
          other.incoming == incoming &&
          other.holding == holding;

  @override
  int get hashCode => incoming.hashCode + holding.hashCode;

  factory CustodyInbox.fromJson(Map<String, dynamic> json) =>
      _$CustodyInboxFromJson(json);

  Map<String, dynamic> toJson() => _$CustodyInboxToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
