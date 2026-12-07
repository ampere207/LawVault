//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/dossier.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DossierList {
  /// Returns a new [DossierList] instance.
  DossierList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<Dossier> items;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is DossierList && other.items == items;

  @override
  int get hashCode => items.hashCode;

  factory DossierList.fromJson(Map<String, dynamic> json) =>
      _$DossierListFromJson(json);

  Map<String, dynamic> toJson() => _$DossierListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
