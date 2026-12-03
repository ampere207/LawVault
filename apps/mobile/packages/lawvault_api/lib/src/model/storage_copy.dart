//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'storage_copy.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StorageCopy {
  /// Returns a new [StorageCopy] instance.
  StorageCopy({
    required this.backend,

    required this.isPrimary,

    required this.locator,

    required this.ciphertextSha256,

    required this.state,

    required this.lastVerifiedAt,
  });

  @JsonKey(name: r'backend', required: true, includeIfNull: false)
  final StorageCopyBackendEnum backend;

  @JsonKey(name: r'isPrimary', required: true, includeIfNull: false)
  final bool isPrimary;

  @JsonKey(name: r'locator', required: true, includeIfNull: false)
  final String locator;

  @JsonKey(name: r'ciphertextSha256', required: true, includeIfNull: false)
  final String ciphertextSha256;

  @JsonKey(name: r'state', required: true, includeIfNull: false)
  final StorageCopyStateEnum state;

  @JsonKey(name: r'lastVerifiedAt', required: true, includeIfNull: true)
  final DateTime? lastVerifiedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StorageCopy &&
          other.backend == backend &&
          other.isPrimary == isPrimary &&
          other.locator == locator &&
          other.ciphertextSha256 == ciphertextSha256 &&
          other.state == state &&
          other.lastVerifiedAt == lastVerifiedAt;

  @override
  int get hashCode =>
      backend.hashCode +
      isPrimary.hashCode +
      locator.hashCode +
      ciphertextSha256.hashCode +
      state.hashCode +
      (lastVerifiedAt == null ? 0 : lastVerifiedAt.hashCode);

  factory StorageCopy.fromJson(Map<String, dynamic> json) =>
      _$StorageCopyFromJson(json);

  Map<String, dynamic> toJson() => _$StorageCopyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum StorageCopyBackendEnum {
  @JsonValue(r'IPFS')
  IPFS(r'IPFS'),
  @JsonValue(r'S3')
  S3(r'S3'),
  @JsonValue(r'LOCAL')
  LOCAL(r'LOCAL');

  const StorageCopyBackendEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum StorageCopyStateEnum {
  @JsonValue(r'HEALTHY')
  HEALTHY(r'HEALTHY'),
  @JsonValue(r'UNAVAILABLE')
  UNAVAILABLE(r'UNAVAILABLE'),
  @JsonValue(r'MISSING')
  MISSING(r'MISSING'),
  @JsonValue(r'CORRUPT')
  CORRUPT(r'CORRUPT');

  const StorageCopyStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
