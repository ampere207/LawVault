//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/sensitivity.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_case_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateCaseRequest {
  /// Returns a new [CreateCaseRequest] instance.
  CreateCaseRequest({
    required this.title,

    this.description,

    this.firNumber,

    required this.policeStation,

    this.offenceSections,

    this.sensitivity = Sensitivity.NORMAL,
  });

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final String? description;

  @JsonKey(name: r'firNumber', required: false, includeIfNull: false)
  final String? firNumber;

  @JsonKey(name: r'policeStation', required: true, includeIfNull: false)
  final String policeStation;

  @JsonKey(name: r'offenceSections', required: false, includeIfNull: false)
  final List<String>? offenceSections;

  @JsonKey(
    defaultValue: Sensitivity.NORMAL,
    name: r'sensitivity',
    required: false,
    includeIfNull: false,
  )
  final Sensitivity? sensitivity;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateCaseRequest &&
          other.title == title &&
          other.description == description &&
          other.firNumber == firNumber &&
          other.policeStation == policeStation &&
          other.offenceSections == offenceSections &&
          other.sensitivity == sensitivity;

  @override
  int get hashCode =>
      title.hashCode +
      description.hashCode +
      firNumber.hashCode +
      policeStation.hashCode +
      offenceSections.hashCode +
      sensitivity.hashCode;

  factory CreateCaseRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateCaseRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCaseRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
