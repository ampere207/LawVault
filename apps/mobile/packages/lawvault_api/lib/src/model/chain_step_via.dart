//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'chain_step_via.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChainStepVia {
  /// Returns a new [ChainStepVia] instance.
  ChainStepVia({
    required this.suggestionId,

    required this.relation,

    required this.status,

    required this.confidence,

    required this.reasons,
  });

  @JsonKey(name: r'suggestionId', required: true, includeIfNull: true)
  final String? suggestionId;

  @JsonKey(name: r'relation', required: true, includeIfNull: false)
  final String relation;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final String status;

  @JsonKey(name: r'confidence', required: true, includeIfNull: false)
  final num confidence;

  @JsonKey(name: r'reasons', required: true, includeIfNull: false)
  final List<String> reasons;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChainStepVia &&
          other.suggestionId == suggestionId &&
          other.relation == relation &&
          other.status == status &&
          other.confidence == confidence &&
          other.reasons == reasons;

  @override
  int get hashCode =>
      (suggestionId == null ? 0 : suggestionId.hashCode) +
      relation.hashCode +
      status.hashCode +
      confidence.hashCode +
      reasons.hashCode;

  factory ChainStepVia.fromJson(Map<String, dynamic> json) =>
      _$ChainStepViaFromJson(json);

  Map<String, dynamic> toJson() => _$ChainStepViaToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
