//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'correlation_rescore.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CorrelationRescore {
  /// Returns a new [CorrelationRescore] instance.
  CorrelationRescore({required this.queued});

  @JsonKey(name: r'queued', required: true, includeIfNull: false)
  final bool queued;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CorrelationRescore && other.queued == queued;

  @override
  int get hashCode => queued.hashCode;

  factory CorrelationRescore.fromJson(Map<String, dynamic> json) =>
      _$CorrelationRescoreFromJson(json);

  Map<String, dynamic> toJson() => _$CorrelationRescoreToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
