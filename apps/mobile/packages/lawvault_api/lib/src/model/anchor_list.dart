//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/anchor.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'anchor_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AnchorList {
  /// Returns a new [AnchorList] instance.
  AnchorList({
    required this.items,

    required this.mode,

    required this.intervalSeconds,

    required this.unanchoredEvents,
  });

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<Anchor> items;

  @JsonKey(name: r'mode', required: true, includeIfNull: false)
  final AnchorListModeEnum mode;

  @JsonKey(name: r'intervalSeconds', required: true, includeIfNull: false)
  final int intervalSeconds;

  /// Ledger events not yet in any batch.
  @JsonKey(name: r'unanchoredEvents', required: true, includeIfNull: false)
  final int unanchoredEvents;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnchorList &&
          other.items == items &&
          other.mode == mode &&
          other.intervalSeconds == intervalSeconds &&
          other.unanchoredEvents == unanchoredEvents;

  @override
  int get hashCode =>
      items.hashCode +
      mode.hashCode +
      intervalSeconds.hashCode +
      unanchoredEvents.hashCode;

  factory AnchorList.fromJson(Map<String, dynamic> json) =>
      _$AnchorListFromJson(json);

  Map<String, dynamic> toJson() => _$AnchorListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AnchorListModeEnum {
  @JsonValue(r'noop')
  noop(r'noop'),
  @JsonValue(r'amoy')
  amoy(r'amoy'),
  @JsonValue(r'ots')
  ots(r'ots');

  const AnchorListModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
