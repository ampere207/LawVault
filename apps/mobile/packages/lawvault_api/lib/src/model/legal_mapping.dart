//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/legal_mapping_from.dart';
import 'package:lawvault_api/src/model/legal_mapping_source.dart';
import 'package:lawvault_api/src/model/legal_mapping_targets_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'legal_mapping.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LegalMapping {
  /// Returns a new [LegalMapping] instance.
  LegalMapping({
    required this.from,

    required this.targets,

    required this.source_,
  });

  @JsonKey(name: r'from', required: true, includeIfNull: false)
  final LegalMappingFrom from;

  @JsonKey(name: r'targets', required: true, includeIfNull: false)
  final List<LegalMappingTargetsInner> targets;

  @JsonKey(name: r'source', required: true, includeIfNull: true)
  final LegalMappingSource? source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalMapping &&
          other.from == from &&
          other.targets == targets &&
          other.source_ == source_;

  @override
  int get hashCode =>
      from.hashCode +
      targets.hashCode +
      (source_ == null ? 0 : source_.hashCode);

  factory LegalMapping.fromJson(Map<String, dynamic> json) =>
      _$LegalMappingFromJson(json);

  Map<String, dynamic> toJson() => _$LegalMappingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
