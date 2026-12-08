//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier_manifest_items_inner_anchor.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DossierManifestItemsInnerAnchor {
  /// Returns a new [DossierManifestItemsInnerAnchor] instance.
  DossierManifestItemsInnerAnchor({
    required this.batchId,

    required this.root,

    required this.network,

    required this.tx,
  });

  @JsonKey(name: r'batchId', required: true, includeIfNull: false)
  final int batchId;

  @JsonKey(name: r'root', required: true, includeIfNull: false)
  final String root;

  @JsonKey(name: r'network', required: true, includeIfNull: false)
  final DossierManifestItemsInnerAnchorNetworkEnum network;

  @JsonKey(name: r'tx', required: true, includeIfNull: true)
  final String? tx;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DossierManifestItemsInnerAnchor &&
          other.batchId == batchId &&
          other.root == root &&
          other.network == network &&
          other.tx == tx;

  @override
  int get hashCode =>
      batchId.hashCode +
      root.hashCode +
      network.hashCode +
      (tx == null ? 0 : tx.hashCode);

  factory DossierManifestItemsInnerAnchor.fromJson(Map<String, dynamic> json) =>
      _$DossierManifestItemsInnerAnchorFromJson(json);

  Map<String, dynamic> toJson() =>
      _$DossierManifestItemsInnerAnchorToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DossierManifestItemsInnerAnchorNetworkEnum {
  @JsonValue(r'polygon-amoy')
  polygonAmoy(r'polygon-amoy'),
  @JsonValue(r'opentimestamps')
  opentimestamps(r'opentimestamps');

  const DossierManifestItemsInnerAnchorNetworkEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
