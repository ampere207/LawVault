//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/sec63_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sec63_certificate_history_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Sec63CertificateHistoryInner {
  /// Returns a new [Sec63CertificateHistoryInner] instance.
  Sec63CertificateHistoryInner({
    required this.version,

    required this.status,

    required this.createdAt,
  });

  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final Sec63Status status;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sec63CertificateHistoryInner &&
          other.version == version &&
          other.status == status &&
          other.createdAt == createdAt;

  @override
  int get hashCode => version.hashCode + status.hashCode + createdAt.hashCode;

  factory Sec63CertificateHistoryInner.fromJson(Map<String, dynamic> json) =>
      _$Sec63CertificateHistoryInnerFromJson(json);

  Map<String, dynamic> toJson() => _$Sec63CertificateHistoryInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
