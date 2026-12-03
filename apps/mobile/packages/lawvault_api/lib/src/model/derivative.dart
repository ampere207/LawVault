//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'derivative.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Derivative {
  /// Returns a new [Derivative] instance.
  Derivative({
    required this.id,

    required this.code,

    required this.pipeline,

    required this.name,

    required this.label,

    required this.mimeType,

    required this.sha256,

    required this.sizeBytes,

    required this.onLedger,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'pipeline', required: true, includeIfNull: false)
  final String pipeline;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'label', required: true, includeIfNull: true)
  final String? label;

  @JsonKey(name: r'mimeType', required: true, includeIfNull: false)
  final String mimeType;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'onLedger', required: true, includeIfNull: false)
  final bool onLedger;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Derivative &&
          other.id == id &&
          other.code == code &&
          other.pipeline == pipeline &&
          other.name == name &&
          other.label == label &&
          other.mimeType == mimeType &&
          other.sha256 == sha256 &&
          other.sizeBytes == sizeBytes &&
          other.onLedger == onLedger;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      pipeline.hashCode +
      name.hashCode +
      (label == null ? 0 : label.hashCode) +
      mimeType.hashCode +
      sha256.hashCode +
      sizeBytes.hashCode +
      onLedger.hashCode;

  factory Derivative.fromJson(Map<String, dynamic> json) =>
      _$DerivativeFromJson(json);

  Map<String, dynamic> toJson() => _$DerivativeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
