// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evidence_detail_can.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EvidenceDetailCanCWProxy {
  EvidenceDetailCan viewContent(bool viewContent);

  EvidenceDetailCan verify(bool verify);

  EvidenceDetailCan reviewMalware(bool reviewMalware);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetailCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetailCan(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetailCan call({bool viewContent, bool verify, bool reviewMalware});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEvidenceDetailCan.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEvidenceDetailCan.copyWith.fieldName(...)`
class _$EvidenceDetailCanCWProxyImpl implements _$EvidenceDetailCanCWProxy {
  const _$EvidenceDetailCanCWProxyImpl(this._value);

  final EvidenceDetailCan _value;

  @override
  EvidenceDetailCan viewContent(bool viewContent) =>
      this(viewContent: viewContent);

  @override
  EvidenceDetailCan verify(bool verify) => this(verify: verify);

  @override
  EvidenceDetailCan reviewMalware(bool reviewMalware) =>
      this(reviewMalware: reviewMalware);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EvidenceDetailCan(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EvidenceDetailCan(...).copyWith(id: 12, name: "My name")
  /// ````
  EvidenceDetailCan call({
    Object? viewContent = const $CopyWithPlaceholder(),
    Object? verify = const $CopyWithPlaceholder(),
    Object? reviewMalware = const $CopyWithPlaceholder(),
  }) {
    return EvidenceDetailCan(
      viewContent: viewContent == const $CopyWithPlaceholder()
          ? _value.viewContent
          // ignore: cast_nullable_to_non_nullable
          : viewContent as bool,
      verify: verify == const $CopyWithPlaceholder()
          ? _value.verify
          // ignore: cast_nullable_to_non_nullable
          : verify as bool,
      reviewMalware: reviewMalware == const $CopyWithPlaceholder()
          ? _value.reviewMalware
          // ignore: cast_nullable_to_non_nullable
          : reviewMalware as bool,
    );
  }
}

extension $EvidenceDetailCanCopyWith on EvidenceDetailCan {
  /// Returns a callable class that can be used as follows: `instanceOfEvidenceDetailCan.copyWith(...)` or like so:`instanceOfEvidenceDetailCan.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EvidenceDetailCanCWProxy get copyWith =>
      _$EvidenceDetailCanCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EvidenceDetailCan _$EvidenceDetailCanFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EvidenceDetailCan', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['viewContent', 'verify', 'reviewMalware'],
      );
      final val = EvidenceDetailCan(
        viewContent: $checkedConvert('viewContent', (v) => v as bool),
        verify: $checkedConvert('verify', (v) => v as bool),
        reviewMalware: $checkedConvert('reviewMalware', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$EvidenceDetailCanToJson(EvidenceDetailCan instance) =>
    <String, dynamic>{
      'viewContent': instance.viewContent,
      'verify': instance.verify,
      'reviewMalware': instance.reviewMalware,
    };
