// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sec63_version.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$Sec63VersionCWProxy {
  Sec63Version version(int version);

  Sec63Version status(Sec63Status status);

  Sec63Version templateVersion(String templateVersion);

  Sec63Version fields(Sec63Values fields);

  Sec63Version contentSha256(String contentSha256);

  Sec63Version author(PersonRef? author);

  Sec63Version createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63Version(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63Version(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63Version call({
    int version,
    Sec63Status status,
    String templateVersion,
    Sec63Values fields,
    String contentSha256,
    PersonRef? author,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSec63Version.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSec63Version.copyWith.fieldName(...)`
class _$Sec63VersionCWProxyImpl implements _$Sec63VersionCWProxy {
  const _$Sec63VersionCWProxyImpl(this._value);

  final Sec63Version _value;

  @override
  Sec63Version version(int version) => this(version: version);

  @override
  Sec63Version status(Sec63Status status) => this(status: status);

  @override
  Sec63Version templateVersion(String templateVersion) =>
      this(templateVersion: templateVersion);

  @override
  Sec63Version fields(Sec63Values fields) => this(fields: fields);

  @override
  Sec63Version contentSha256(String contentSha256) =>
      this(contentSha256: contentSha256);

  @override
  Sec63Version author(PersonRef? author) => this(author: author);

  @override
  Sec63Version createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63Version(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63Version(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63Version call({
    Object? version = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? templateVersion = const $CopyWithPlaceholder(),
    Object? fields = const $CopyWithPlaceholder(),
    Object? contentSha256 = const $CopyWithPlaceholder(),
    Object? author = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return Sec63Version(
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as int,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as Sec63Status,
      templateVersion: templateVersion == const $CopyWithPlaceholder()
          ? _value.templateVersion
          // ignore: cast_nullable_to_non_nullable
          : templateVersion as String,
      fields: fields == const $CopyWithPlaceholder()
          ? _value.fields
          // ignore: cast_nullable_to_non_nullable
          : fields as Sec63Values,
      contentSha256: contentSha256 == const $CopyWithPlaceholder()
          ? _value.contentSha256
          // ignore: cast_nullable_to_non_nullable
          : contentSha256 as String,
      author: author == const $CopyWithPlaceholder()
          ? _value.author
          // ignore: cast_nullable_to_non_nullable
          : author as PersonRef?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $Sec63VersionCopyWith on Sec63Version {
  /// Returns a callable class that can be used as follows: `instanceOfSec63Version.copyWith(...)` or like so:`instanceOfSec63Version.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$Sec63VersionCWProxy get copyWith => _$Sec63VersionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Sec63Version _$Sec63VersionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Sec63Version', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'version',
          'status',
          'templateVersion',
          'fields',
          'contentSha256',
          'author',
          'createdAt',
        ],
      );
      final val = Sec63Version(
        version: $checkedConvert('version', (v) => (v as num).toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$Sec63StatusEnumMap, v),
        ),
        templateVersion: $checkedConvert('templateVersion', (v) => v as String),
        fields: $checkedConvert(
          'fields',
          (v) => Sec63Values.fromJson(v as Map<String, dynamic>),
        ),
        contentSha256: $checkedConvert('contentSha256', (v) => v as String),
        author: $checkedConvert(
          'author',
          (v) =>
              v == null ? null : PersonRef.fromJson(v as Map<String, dynamic>),
        ),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$Sec63VersionToJson(Sec63Version instance) =>
    <String, dynamic>{
      'version': instance.version,
      'status': _$Sec63StatusEnumMap[instance.status]!,
      'templateVersion': instance.templateVersion,
      'fields': instance.fields.toJson(),
      'contentSha256': instance.contentSha256,
      'author': instance.author?.toJson(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$Sec63StatusEnumMap = {
  Sec63Status.DRAFT: 'DRAFT',
  Sec63Status.FINAL: 'FINAL',
};
