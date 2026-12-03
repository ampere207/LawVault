//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/evidence_source.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/sensitivity.dart';
import 'package:lawvault_api/src/model/integrity_state.dart';
import 'package:lawvault_api/src/model/media_type.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:lawvault_api/src/model/evidence_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'evidence_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EvidenceSummary {
  /// Returns a new [EvidenceSummary] instance.
  EvidenceSummary({
    required this.id,

    required this.code,

    required this.caseId,

    required this.title,

    required this.mediaType,

    required this.mimeType,

    required this.sizeBytes,

    required this.sha256,

    required this.originalFilename,

    required this.sensitivity,

    required this.status,

    required this.integrity,

    required this.lastVerifiedAt,

    required this.source_,

    required this.onLedger,

    required this.holderOrg,

    required this.uploadedBy,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'caseId', required: true, includeIfNull: false)
  final String caseId;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'mediaType', required: true, includeIfNull: false)
  final MediaType mediaType;

  @JsonKey(name: r'mimeType', required: true, includeIfNull: false)
  final String mimeType;

  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  @JsonKey(name: r'originalFilename', required: true, includeIfNull: false)
  final String originalFilename;

  @JsonKey(name: r'sensitivity', required: true, includeIfNull: false)
  final Sensitivity sensitivity;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final EvidenceStatus status;

  @JsonKey(name: r'integrity', required: true, includeIfNull: false)
  final IntegrityState integrity;

  @JsonKey(name: r'lastVerifiedAt', required: true, includeIfNull: true)
  final DateTime? lastVerifiedAt;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final EvidenceSource source_;

  @JsonKey(name: r'onLedger', required: true, includeIfNull: false)
  final bool onLedger;

  @JsonKey(name: r'holderOrg', required: true, includeIfNull: true)
  final OrgCode? holderOrg;

  @JsonKey(name: r'uploadedBy', required: true, includeIfNull: false)
  final PersonRef uploadedBy;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvidenceSummary &&
          other.id == id &&
          other.code == code &&
          other.caseId == caseId &&
          other.title == title &&
          other.mediaType == mediaType &&
          other.mimeType == mimeType &&
          other.sizeBytes == sizeBytes &&
          other.sha256 == sha256 &&
          other.originalFilename == originalFilename &&
          other.sensitivity == sensitivity &&
          other.status == status &&
          other.integrity == integrity &&
          other.lastVerifiedAt == lastVerifiedAt &&
          other.source_ == source_ &&
          other.onLedger == onLedger &&
          other.holderOrg == holderOrg &&
          other.uploadedBy == uploadedBy &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      caseId.hashCode +
      title.hashCode +
      mediaType.hashCode +
      mimeType.hashCode +
      sizeBytes.hashCode +
      sha256.hashCode +
      originalFilename.hashCode +
      sensitivity.hashCode +
      status.hashCode +
      integrity.hashCode +
      (lastVerifiedAt == null ? 0 : lastVerifiedAt.hashCode) +
      source_.hashCode +
      onLedger.hashCode +
      (holderOrg == null ? 0 : holderOrg.hashCode) +
      uploadedBy.hashCode +
      createdAt.hashCode;

  factory EvidenceSummary.fromJson(Map<String, dynamic> json) =>
      _$EvidenceSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$EvidenceSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
