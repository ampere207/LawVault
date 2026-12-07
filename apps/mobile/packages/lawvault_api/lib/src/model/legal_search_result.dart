//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/legal_hit.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_search_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalSearchResult {
  /// Returns a new [LegalSearchResult] instance.
  LegalSearchResult({required this.items, required this.corpusEmpty});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<LegalHit> items;

  /// No official text has been ingested yet.
  @JsonKey(name: r'corpusEmpty', required: true, includeIfNull: false)
  final bool corpusEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalSearchResult &&
          other.items == items &&
          other.corpusEmpty == corpusEmpty;

  @override
  int get hashCode => items.hashCode + corpusEmpty.hashCode;

  factory LegalSearchResult.fromJson(Map<String, dynamic> json) =>
      _$LegalSearchResultFromJson(json);

  Map<String, dynamic> toJson() => _$LegalSearchResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
