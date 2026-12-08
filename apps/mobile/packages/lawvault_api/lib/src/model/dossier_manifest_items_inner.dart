//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/dossier_manifest_items_inner_anchor.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dossier_manifest_items_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DossierManifestItemsInner {
  /// Returns a new [DossierManifestItemsInner] instance.
  DossierManifestItemsInner({
    required this.evidenceId,

    required this.code,

    required this.sha256,

    required this.ledgerTx,

    required this.custodyEvents,

    required this.lastCustodySeq,

    required this.anchor,
  });

  @JsonKey(name: r'evidenceId', required: true, includeIfNull: false)
  final String evidenceId;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  @JsonKey(name: r'ledgerTx', required: true, includeIfNull: true)
  final String? ledgerTx;

  @JsonKey(name: r'custodyEvents', required: true, includeIfNull: false)
  final int custodyEvents;

  @JsonKey(name: r'lastCustodySeq', required: true, includeIfNull: false)
  final int lastCustodySeq;

  @JsonKey(name: r'anchor', required: true, includeIfNull: true)
  final DossierManifestItemsInnerAnchor? anchor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DossierManifestItemsInner &&
          other.evidenceId == evidenceId &&
          other.code == code &&
          other.sha256 == sha256 &&
          other.ledgerTx == ledgerTx &&
          other.custodyEvents == custodyEvents &&
          other.lastCustodySeq == lastCustodySeq &&
          other.anchor == anchor;

  @override
  int get hashCode =>
      evidenceId.hashCode +
      code.hashCode +
      sha256.hashCode +
      (ledgerTx == null ? 0 : ledgerTx.hashCode) +
      custodyEvents.hashCode +
      lastCustodySeq.hashCode +
      (anchor == null ? 0 : anchor.hashCode);

  factory DossierManifestItemsInner.fromJson(Map<String, dynamic> json) =>
      _$DossierManifestItemsInnerFromJson(json);

  Map<String, dynamic> toJson() => _$DossierManifestItemsInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
