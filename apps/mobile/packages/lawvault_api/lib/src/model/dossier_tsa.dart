//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier_tsa.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DossierTsa {
  /// Returns a new [DossierTsa] instance.
  DossierTsa({required this.name, required this.genTime});

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'genTime', required: true, includeIfNull: false)
  final DateTime genTime;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DossierTsa && other.name == name && other.genTime == genTime;

  @override
  int get hashCode => name.hashCode + genTime.hashCode;

  factory DossierTsa.fromJson(Map<String, dynamic> json) =>
      _$DossierTsaFromJson(json);

  Map<String, dynamic> toJson() => _$DossierTsaToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
