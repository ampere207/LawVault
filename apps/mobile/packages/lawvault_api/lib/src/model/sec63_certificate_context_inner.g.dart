// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sec63_certificate_context_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$Sec63CertificateContextInnerCWProxy {
  Sec63CertificateContextInner label(String label);

  Sec63CertificateContextInner value(String value);

  Sec63CertificateContextInner source_(String source_);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63CertificateContextInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63CertificateContextInner(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63CertificateContextInner call({
    String label,
    String value,
    String source_,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSec63CertificateContextInner.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSec63CertificateContextInner.copyWith.fieldName(...)`
class _$Sec63CertificateContextInnerCWProxyImpl
    implements _$Sec63CertificateContextInnerCWProxy {
  const _$Sec63CertificateContextInnerCWProxyImpl(this._value);

  final Sec63CertificateContextInner _value;

  @override
  Sec63CertificateContextInner label(String label) => this(label: label);

  @override
  Sec63CertificateContextInner value(String value) => this(value: value);

  @override
  Sec63CertificateContextInner source_(String source_) =>
      this(source_: source_);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Sec63CertificateContextInner(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Sec63CertificateContextInner(...).copyWith(id: 12, name: "My name")
  /// ````
  Sec63CertificateContextInner call({
    Object? label = const $CopyWithPlaceholder(),
    Object? value = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return Sec63CertificateContextInner(
      label: label == const $CopyWithPlaceholder()
          ? _value.label
          // ignore: cast_nullable_to_non_nullable
          : label as String,
      value: value == const $CopyWithPlaceholder()
          ? _value.value
          // ignore: cast_nullable_to_non_nullable
          : value as String,
      source_: source_ == const $CopyWithPlaceholder()
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as String,
    );
  }
}

extension $Sec63CertificateContextInnerCopyWith
    on Sec63CertificateContextInner {
  /// Returns a callable class that can be used as follows: `instanceOfSec63CertificateContextInner.copyWith(...)` or like so:`instanceOfSec63CertificateContextInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$Sec63CertificateContextInnerCWProxy get copyWith =>
      _$Sec63CertificateContextInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Sec63CertificateContextInner _$Sec63CertificateContextInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Sec63CertificateContextInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['label', 'value', 'source']);
  final val = Sec63CertificateContextInner(
    label: $checkedConvert('label', (v) => v as String),
    value: $checkedConvert('value', (v) => v as String),
    source_: $checkedConvert('source', (v) => v as String),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$Sec63CertificateContextInnerToJson(
  Sec63CertificateContextInner instance,
) => <String, dynamic>{
  'label': instance.label,
  'value': instance.value,
  'source': instance.source_,
};
