//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/sensitivity.dart';
import 'package:lawvault_api/src/model/case_role.dart';
import 'package:lawvault_api/src/model/org_code.dart';
import 'package:lawvault_api/src/model/case_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'case_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CaseSummary {
  /// Returns a new [CaseSummary] instance.
  CaseSummary({
    required this.id,

    required this.code,

    required this.title,

    required this.status,

    required this.sensitivity,

    required this.org,

    required this.policeStation,

    required this.firNumber,

    required this.offenceSections,

    required this.lead,

    required this.myRole,

    required this.evidenceCount,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final CaseStatus status;

  @JsonKey(name: r'sensitivity', required: true, includeIfNull: false)
  final Sensitivity sensitivity;

  @JsonKey(name: r'org', required: true, includeIfNull: false)
  final OrgCode org;

  @JsonKey(name: r'policeStation', required: true, includeIfNull: false)
  final String policeStation;

  @JsonKey(name: r'firNumber', required: true, includeIfNull: true)
  final String? firNumber;

  @JsonKey(name: r'offenceSections', required: true, includeIfNull: false)
  final List<String> offenceSections;

  @JsonKey(name: r'lead', required: true, includeIfNull: false)
  final PersonRef lead;

  @JsonKey(name: r'myRole', required: true, includeIfNull: true)
  final CaseRole? myRole;

  @JsonKey(name: r'evidenceCount', required: true, includeIfNull: false)
  final int evidenceCount;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaseSummary &&
          other.id == id &&
          other.code == code &&
          other.title == title &&
          other.status == status &&
          other.sensitivity == sensitivity &&
          other.org == org &&
          other.policeStation == policeStation &&
          other.firNumber == firNumber &&
          other.offenceSections == offenceSections &&
          other.lead == lead &&
          other.myRole == myRole &&
          other.evidenceCount == evidenceCount &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      title.hashCode +
      status.hashCode +
      sensitivity.hashCode +
      org.hashCode +
      policeStation.hashCode +
      (firNumber == null ? 0 : firNumber.hashCode) +
      offenceSections.hashCode +
      lead.hashCode +
      (myRole == null ? 0 : myRole.hashCode) +
      evidenceCount.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory CaseSummary.fromJson(Map<String, dynamic> json) =>
      _$CaseSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$CaseSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
