//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/legal_hit.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_suggestion.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalSuggestion {
  /// Returns a new [LegalSuggestion] instance.
  LegalSuggestion({
    required this.items,

    required this.lowConfidence,

    required this.notice,

    required this.corpusEmpty,

    required this.droppedUncited,
  });

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<LegalHit> items;

  @JsonKey(name: r'lowConfidence', required: true, includeIfNull: false)
  final bool lowConfidence;

  @JsonKey(name: r'notice', required: true, includeIfNull: false)
  final String notice;

  @JsonKey(name: r'corpusEmpty', required: true, includeIfNull: false)
  final bool corpusEmpty;

  /// Candidates removed because the cited section is not in the stored corpus (expected 0).
  @JsonKey(name: r'droppedUncited', required: true, includeIfNull: false)
  final int droppedUncited;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalSuggestion &&
          other.items == items &&
          other.lowConfidence == lowConfidence &&
          other.notice == notice &&
          other.corpusEmpty == corpusEmpty &&
          other.droppedUncited == droppedUncited;

  @override
  int get hashCode =>
      items.hashCode +
      lowConfidence.hashCode +
      notice.hashCode +
      corpusEmpty.hashCode +
      droppedUncited.hashCode;

  factory LegalSuggestion.fromJson(Map<String, dynamic> json) =>
      _$LegalSuggestionFromJson(json);

  Map<String, dynamic> toJson() => _$LegalSuggestionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
