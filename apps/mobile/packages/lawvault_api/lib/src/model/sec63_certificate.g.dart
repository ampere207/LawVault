// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sec63_certificate.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$Sec63CertificateCWProxy {
  Sec63Certificate evidenceId(String evidenceId);

  Sec63Certificate evidenceCode(String evidenceCode);

  Sec63Certificate part_(Sec63Part part_);

  Sec63Certificate template(Sec63CertificateTemplate template);

  Sec63Certificate fields(List<Sec63Field> fields);

  Sec63Certificate context(List<Sec63CertificateContextInner> context);

  Sec63Certificate latest(Sec63Version? latest);

  Sec63Certificate history(List<Sec63CertificateHistoryInner> history);

  Sec63Certificate canEdit(bool canEdit);

  Sec63Certificate notice(String notice);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63Certificate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63Certificate(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63Certificate call({
    String evidenceId,
    String evidenceCode,
    Sec63Part part_,
    Sec63CertificateTemplate template,
    List<Sec63Field> fields,
    List<Sec63CertificateContextInner> context,
    Sec63Version? latest,
    List<Sec63CertificateHistoryInner> history,
    bool canEdit,
    String notice,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSec63Certificate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSec63Certificate.copyWith.fieldName(...)`
class _$Sec63CertificateCWProxyImpl implements _$Sec63CertificateCWProxy {
  const _$Sec63CertificateCWProxyImpl(this._value);

  final Sec63Certificate _value;

  @override
  Sec63Certificate evidenceId(String evidenceId) =>
      this(evidenceId: evidenceId);

  @override
  Sec63Certificate evidenceCode(String evidenceCode) =>
      this(evidenceCode: evidenceCode);

  @override
  Sec63Certificate part_(Sec63Part part_) => this(part_: part_);

  @override
  Sec63Certificate template(Sec63CertificateTemplate template) =>
      this(template: template);

  @override
  Sec63Certificate fields(List<Sec63Field> fields) => this(fields: fields);

  @override
  Sec63Certificate context(List<Sec63CertificateContextInner> context) =>
      this(context: context);

  @override
  Sec63Certificate latest(Sec63Version? latest) => this(latest: latest);

  @override
  Sec63Certificate history(List<Sec63CertificateHistoryInner> history) =>
      this(history: history);

  @override
  Sec63Certificate canEdit(bool canEdit) => this(canEdit: canEdit);

  @override
  Sec63Certificate notice(String notice) => this(notice: notice);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63Certificate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63Certificate(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63Certificate call({
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? evidenceCode = const $CopyWithPlaceholder(),
    Object? part_ = const $CopyWithPlaceholder(),
    Object? template = const $CopyWithPlaceholder(),
    Object? fields = const $CopyWithPlaceholder(),
    Object? context = const $CopyWithPlaceholder(),
    Object? latest = const $CopyWithPlaceholder(),
    Object? history = const $CopyWithPlaceholder(),
    Object? canEdit = const $CopyWithPlaceholder(),
    Object? notice = const $CopyWithPlaceholder(),
  }) {
    return Sec63Certificate(
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      evidenceCode: evidenceCode == const $CopyWithPlaceholder()
          ? _value.evidenceCode
          // ignore: cast_nullable_to_non_nullable
          : evidenceCode as String,
      part_: part_ == const $CopyWithPlaceholder()
          ? _value.part_
          // ignore: cast_nullable_to_non_nullable
          : part_ as Sec63Part,
      template: template == const $CopyWithPlaceholder()
          ? _value.template
          // ignore: cast_nullable_to_non_nullable
          : template as Sec63CertificateTemplate,
      fields: fields == const $CopyWithPlaceholder()
          ? _value.fields
          // ignore: cast_nullable_to_non_nullable
          : fields as List<Sec63Field>,
      context: context == const $CopyWithPlaceholder()
          ? _value.context
          // ignore: cast_nullable_to_non_nullable
          : context as List<Sec63CertificateContextInner>,
      latest: latest == const $CopyWithPlaceholder()
          ? _value.latest
          // ignore: cast_nullable_to_non_nullable
          : latest as Sec63Version?,
      history: history == const $CopyWithPlaceholder()
          ? _value.history
          // ignore: cast_nullable_to_non_nullable
          : history as List<Sec63CertificateHistoryInner>,
      canEdit: canEdit == const $CopyWithPlaceholder()
          ? _value.canEdit
          // ignore: cast_nullable_to_non_nullable
          : canEdit as bool,
      notice: notice == const $CopyWithPlaceholder()
          ? _value.notice
          // ignore: cast_nullable_to_non_nullable
          : notice as String,
    );
  }
}

extension $Sec63CertificateCopyWith on Sec63Certificate {
  /// Returns a callable class that can be used as follows: `instanceOfSec63Certificate.copyWith(...)` or like so:`instanceOfSec63Certificate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$Sec63CertificateCWProxy get copyWith => _$Sec63CertificateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Sec63Certificate _$Sec63CertificateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Sec63Certificate', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'evidenceId',
      'evidenceCode',
      'part',
      'template',
      'fields',
      'context',
      'latest',
      'history',
      'canEdit',
      'notice',
    ],
  );
  final val = Sec63Certificate(
    evidenceId: $checkedConvert('evidenceId', (v) => v as String),
    evidenceCode: $checkedConvert('evidenceCode', (v) => v as String),
    part_: $checkedConvert('part', (v) => $enumDecode(_$Sec63PartEnumMap, v)),
    template: $checkedConvert(
      'template',
      (v) => Sec63CertificateTemplate.fromJson(v as Map<String, dynamic>),
    ),
    fields: $checkedConvert(
      'fields',
      (v) => (v as List<dynamic>)
          .map((e) => Sec63Field.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    context: $checkedConvert(
      'context',
      (v) => (v as List<dynamic>)
          .map(
            (e) => Sec63CertificateContextInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    latest: $checkedConvert(
      'latest',
      (v) =>
          v == null ? null : Sec63Version.fromJson(v as Map<String, dynamic>),
    ),
    history: $checkedConvert(
      'history',
      (v) => (v as List<dynamic>)
          .map(
            (e) => Sec63CertificateHistoryInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    canEdit: $checkedConvert('canEdit', (v) => v as bool),
    notice: $checkedConvert('notice', (v) => v as String),
  );
  return val;
}, fieldKeyMap: const {'part_': 'part'});

Map<String, dynamic> _$Sec63CertificateToJson(Sec63Certificate instance) =>
    <String, dynamic>{
      'evidenceId': instance.evidenceId,
      'evidenceCode': instance.evidenceCode,
      'part': _$Sec63PartEnumMap[instance.part_]!,
      'template': instance.template.toJson(),
      'fields': instance.fields.map((e) => e.toJson()).toList(),
      'context': instance.context.map((e) => e.toJson()).toList(),
      'latest': instance.latest?.toJson(),
      'history': instance.history.map((e) => e.toJson()).toList(),
      'canEdit': instance.canEdit,
      'notice': instance.notice,
    };

const _$Sec63PartEnumMap = {Sec63Part.A: 'A', Sec63Part.B: 'B'};
