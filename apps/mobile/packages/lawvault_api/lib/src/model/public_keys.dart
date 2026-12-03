//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lawvault_api/src/model/public_keys_keys_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_keys.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicKeys {
  /// Returns a new [PublicKeys] instance.
  PublicKeys({required this.keys});

  @JsonKey(name: r'keys', required: true, includeIfNull: false)
  final List<PublicKeysKeysInner> keys;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PublicKeys && other.keys == keys;

  @override
  int get hashCode => keys.hashCode;

  factory PublicKeys.fromJson(Map<String, dynamic> json) =>
      _$PublicKeysFromJson(json);

  Map<String, dynamic> toJson() => _$PublicKeysToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
