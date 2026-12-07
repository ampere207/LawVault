// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sec63_certificate_template.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$Sec63CertificateTemplateCWProxy {
  Sec63CertificateTemplate version(String version);

  Sec63CertificateTemplate reference(String reference);

  Sec63CertificateTemplate sourceKey(String sourceKey);

  Sec63CertificateTemplate sourceSha256(String sourceSha256);

  Sec63CertificateTemplate heading(List<String> heading);

  Sec63CertificateTemplate title(String title);

  Sec63CertificateTemplate filledBy(String filledBy);

  Sec63CertificateTemplate lines(List<String> lines);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63CertificateTemplate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63CertificateTemplate(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63CertificateTemplate call({
    String version,
    String reference,
    String sourceKey,
    String sourceSha256,
    List<String> heading,
    String title,
    String filledBy,
    List<String> lines,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSec63CertificateTemplate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSec63CertificateTemplate.copyWith.fieldName(...)`
class _$Sec63CertificateTemplateCWProxyImpl
    implements _$Sec63CertificateTemplateCWProxy {
  const _$Sec63CertificateTemplateCWProxyImpl(this._value);

  final Sec63CertificateTemplate _value;

  @override
  Sec63CertificateTemplate version(String version) => this(version: version);

  @override
  Sec63CertificateTemplate reference(String reference) =>
      this(reference: reference);

  @override
  Sec63CertificateTemplate sourceKey(String sourceKey) =>
      this(sourceKey: sourceKey);

  @override
  Sec63CertificateTemplate sourceSha256(String sourceSha256) =>
      this(sourceSha256: sourceSha256);

  @override
  Sec63CertificateTemplate heading(List<String> heading) =>
      this(heading: heading);

  @override
  Sec63CertificateTemplate title(String title) => this(title: title);

  @override
  Sec63CertificateTemplate filledBy(String filledBy) =>
      this(filledBy: filledBy);

  @override
  Sec63CertificateTemplate lines(List<String> lines) => this(lines: lines);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63CertificateTemplate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63CertificateTemplate(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63CertificateTemplate call({
    Object? version = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? sourceKey = const $CopyWithPlaceholder(),
    Object? sourceSha256 = const $CopyWithPlaceholder(),
    Object? heading = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? filledBy = const $CopyWithPlaceholder(),
    Object? lines = const $CopyWithPlaceholder(),
  }) {
    return Sec63CertificateTemplate(
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
      reference: reference == const $CopyWithPlaceholder()
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String,
      sourceKey: sourceKey == const $CopyWithPlaceholder()
          ? _value.sourceKey
          // ignore: cast_nullable_to_non_nullable
          : sourceKey as String,
      sourceSha256: sourceSha256 == const $CopyWithPlaceholder()
          ? _value.sourceSha256
          // ignore: cast_nullable_to_non_nullable
          : sourceSha256 as String,
      heading: heading == const $CopyWithPlaceholder()
          ? _value.heading
          // ignore: cast_nullable_to_non_nullable
          : heading as List<String>,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      filledBy: filledBy == const $CopyWithPlaceholder()
          ? _value.filledBy
          // ignore: cast_nullable_to_non_nullable
          : filledBy as String,
      lines: lines == const $CopyWithPlaceholder()
          ? _value.lines
          // ignore: cast_nullable_to_non_nullable
          : lines as List<String>,
    );
  }
}

extension $Sec63CertificateTemplateCopyWith on Sec63CertificateTemplate {
  /// Returns a callable class that can be used as follows: `instanceOfSec63CertificateTemplate.copyWith(...)` or like so:`instanceOfSec63CertificateTemplate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$Sec63CertificateTemplateCWProxy get copyWith =>
      _$Sec63CertificateTemplateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Sec63CertificateTemplate _$Sec63CertificateTemplateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Sec63CertificateTemplate', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'version',
      'reference',
      'sourceKey',
      'sourceSha256',
      'heading',
      'title',
      'filledBy',
      'lines',
    ],
  );
  final val = Sec63CertificateTemplate(
    version: $checkedConvert('version', (v) => v as String),
    reference: $checkedConvert('reference', (v) => v as String),
    sourceKey: $checkedConvert('sourceKey', (v) => v as String),
    sourceSha256: $checkedConvert('sourceSha256', (v) => v as String),
    heading: $checkedConvert(
      'heading',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    title: $checkedConvert('title', (v) => v as String),
    filledBy: $checkedConvert('filledBy', (v) => v as String),
    lines: $checkedConvert(
      'lines',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$Sec63CertificateTemplateToJson(
  Sec63CertificateTemplate instance,
) => <String, dynamic>{
  'version': instance.version,
  'reference': instance.reference,
  'sourceKey': instance.sourceKey,
  'sourceSha256': instance.sourceSha256,
  'heading': instance.heading,
  'title': instance.title,
  'filledBy': instance.filledBy,
  'lines': instance.lines,
};
