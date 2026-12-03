//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/sensitivity.dart';
import 'package:lawvault_api/src/model/case_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_case_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateCaseRequest {
  /// Returns a new [UpdateCaseRequest] instance.
  UpdateCaseRequest({
    this.title,

    this.description,

    this.firNumber,

    this.policeStation,

    this.offenceSections,

    this.status,

    this.sensitivity,
  });

  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final String? title;

  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final String? description;

  @JsonKey(name: r'firNumber', required: false, includeIfNull: false)
  final String? firNumber;

  @JsonKey(name: r'policeStation', required: false, includeIfNull: false)
  final String? policeStation;

  @JsonKey(name: r'offenceSections', required: false, includeIfNull: false)
  final List<String>? offenceSections;

  @JsonKey(name: r'status', required: false, includeIfNull: false)
  final CaseStatus? status;

  @JsonKey(name: r'sensitivity', required: false, includeIfNull: false)
  final Sensitivity? sensitivity;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateCaseRequest &&
          other.title == title &&
          other.description == description &&
          other.firNumber == firNumber &&
          other.policeStation == policeStation &&
          other.offenceSections == offenceSections &&
          other.status == status &&
          other.sensitivity == sensitivity;

  @override
  int get hashCode =>
      title.hashCode +
      (description == null ? 0 : description.hashCode) +
      (firNumber == null ? 0 : firNumber.hashCode) +
      policeStation.hashCode +
      offenceSections.hashCode +
      status.hashCode +
      sensitivity.hashCode;

  factory UpdateCaseRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateCaseRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateCaseRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
