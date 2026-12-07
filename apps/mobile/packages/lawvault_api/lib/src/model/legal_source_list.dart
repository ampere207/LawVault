//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/legal_source.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_source_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalSourceList {
  /// Returns a new [LegalSourceList] instance.
  LegalSourceList({required this.items, required this.mappingCount});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<LegalSource> items;

  @JsonKey(name: r'mappingCount', required: true, includeIfNull: false)
  final int mappingCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalSourceList &&
          other.items == items &&
          other.mappingCount == mappingCount;

  @override
  int get hashCode => items.hashCode + mappingCount.hashCode;

  factory LegalSourceList.fromJson(Map<String, dynamic> json) =>
      _$LegalSourceListFromJson(json);

  Map<String, dynamic> toJson() => _$LegalSourceListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
