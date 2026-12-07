//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sec63_certificate_context_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Sec63CertificateContextInner {
  /// Returns a new [Sec63CertificateContextInner] instance.
  Sec63CertificateContextInner({
    required this.label,

    required this.value,

    required this.source_,
  });

  @JsonKey(name: r'label', required: true, includeIfNull: false)
  final String label;

  @JsonKey(name: r'value', required: true, includeIfNull: false)
  final String value;

  @JsonKey(name: r'source', required: true, includeIfNull: false)
  final String source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sec63CertificateContextInner &&
          other.label == label &&
          other.value == value &&
          other.source_ == source_;

  @override
  int get hashCode => label.hashCode + value.hashCode + source_.hashCode;

  factory Sec63CertificateContextInner.fromJson(Map<String, dynamic> json) =>
      _$Sec63CertificateContextInnerFromJson(json);

  Map<String, dynamic> toJson() => _$Sec63CertificateContextInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
