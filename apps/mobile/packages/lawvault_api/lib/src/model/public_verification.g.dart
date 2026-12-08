// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_verification.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicVerificationCWProxy {
  PublicVerification kind(PublicVerificationKindEnum kind);

  PublicVerification code(String code);

  PublicVerification mediaType(MediaType mediaType);

  PublicVerification sizeBytes(int sizeBytes);

  PublicVerification sha256(String sha256);

  PublicVerification registeredAt(DateTime? registeredAt);

  PublicVerification ledger(PublicVerificationLedger ledger);

  PublicVerification custodyEventCount(int custodyEventCount);

  PublicVerification lastIntegrityCheck(
    PublicVerificationLastIntegrityCheck? lastIntegrityCheck,
  );

  PublicVerification integrity(PublicVerificationIntegrityEnum integrity);

  PublicVerification anchor(PublicAnchorProof? anchor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicVerification(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicVerification(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicVerification call({
    PublicVerificationKindEnum kind,
    String code,
    MediaType mediaType,
    int sizeBytes,
    String sha256,
    DateTime? registeredAt,
    PublicVerificationLedger ledger,
    int custodyEventCount,
    PublicVerificationLastIntegrityCheck? lastIntegrityCheck,
    PublicVerificationIntegrityEnum integrity,
    PublicAnchorProof? anchor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicVerification.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicVerification.copyWith.fieldName(...)`
class _$PublicVerificationCWProxyImpl implements _$PublicVerificationCWProxy {
  const _$PublicVerificationCWProxyImpl(this._value);

  final PublicVerification _value;

  @override
  PublicVerification kind(PublicVerificationKindEnum kind) => this(kind: kind);

  @override
  PublicVerification code(String code) => this(code: code);

  @override
  PublicVerification mediaType(MediaType mediaType) =>
      this(mediaType: mediaType);

  @override
  PublicVerification sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  PublicVerification sha256(String sha256) => this(sha256: sha256);

  @override
  PublicVerification registeredAt(DateTime? registeredAt) =>
      this(registeredAt: registeredAt);

  @override
  PublicVerification ledger(PublicVerificationLedger ledger) =>
      this(ledger: ledger);

  @override
  PublicVerification custodyEventCount(int custodyEventCount) =>
      this(custodyEventCount: custodyEventCount);

  @override
  PublicVerification lastIntegrityCheck(
    PublicVerificationLastIntegrityCheck? lastIntegrityCheck,
  ) => this(lastIntegrityCheck: lastIntegrityCheck);

  @override
  PublicVerification integrity(PublicVerificationIntegrityEnum integrity) =>
      this(integrity: integrity);

  @override
  PublicVerification anchor(PublicAnchorProof? anchor) => this(anchor: anchor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicVerification(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicVerification(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicVerification call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? mediaType = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? registeredAt = const $CopyWithPlaceholder(),
    Object? ledger = const $CopyWithPlaceholder(),
    Object? custodyEventCount = const $CopyWithPlaceholder(),
    Object? lastIntegrityCheck = const $CopyWithPlaceholder(),
    Object? integrity = const $CopyWithPlaceholder(),
    Object? anchor = const $CopyWithPlaceholder(),
  }) {
    return PublicVerification(
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as PublicVerificationKindEnum,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      mediaType: mediaType == const $CopyWithPlaceholder()
          ? _value.mediaType
          // ignore: cast_nullable_to_non_nullable
          : mediaType as MediaType,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as int,
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String,
      registeredAt: registeredAt == const $CopyWithPlaceholder()
          ? _value.registeredAt
          // ignore: cast_nullable_to_non_nullable
          : registeredAt as DateTime?,
      ledger: ledger == const $CopyWithPlaceholder()
          ? _value.ledger
          // ignore: cast_nullable_to_non_nullable
          : ledger as PublicVerificationLedger,
      custodyEventCount: custodyEventCount == const $CopyWithPlaceholder()
          ? _value.custodyEventCount
          // ignore: cast_nullable_to_non_nullable
          : custodyEventCount as int,
      lastIntegrityCheck: lastIntegrityCheck == const $CopyWithPlaceholder()
          ? _value.lastIntegrityCheck
          // ignore: cast_nullable_to_non_nullable
          : lastIntegrityCheck as PublicVerificationLastIntegrityCheck?,
      integrity: integrity == const $CopyWithPlaceholder()
          ? _value.integrity
          // ignore: cast_nullable_to_non_nullable
          : integrity as PublicVerificationIntegrityEnum,
      anchor: anchor == const $CopyWithPlaceholder()
          ? _value.anchor
          // ignore: cast_nullable_to_non_nullable
          : anchor as PublicAnchorProof?,
    );
  }
}

extension $PublicVerificationCopyWith on PublicVerification {
  /// Returns a callable class that can be used as follows: `instanceOfPublicVerification.copyWith(...)` or like so:`instanceOfPublicVerification.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicVerificationCWProxy get copyWith =>
      _$PublicVerificationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicVerification _$PublicVerificationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicVerification', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'kind',
          'code',
          'mediaType',
          'sizeBytes',
          'sha256',
          'registeredAt',
          'ledger',
          'custodyEventCount',
          'lastIntegrityCheck',
          'integrity',
          'anchor',
        ],
      );
      final val = PublicVerification(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$PublicVerificationKindEnumEnumMap, v),
        ),
        code: $checkedConvert('code', (v) => v as String),
        mediaType: $checkedConvert(
          'mediaType',
          (v) => $enumDecode(_$MediaTypeEnumMap, v),
        ),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
        sha256: $checkedConvert('sha256', (v) => v as String),
        registeredAt: $checkedConvert(
          'registeredAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        ledger: $checkedConvert(
          'ledger',
          (v) => PublicVerificationLedger.fromJson(v as Map<String, dynamic>),
        ),
        custodyEventCount: $checkedConvert(
          'custodyEventCount',
          (v) => (v as num).toInt(),
        ),
        lastIntegrityCheck: $checkedConvert(
          'lastIntegrityCheck',
          (v) => v == null
              ? null
              : PublicVerificationLastIntegrityCheck.fromJson(
                  v as Map<String, dynamic>,
                ),
        ),
        integrity: $checkedConvert(
          'integrity',
          (v) => $enumDecode(_$PublicVerificationIntegrityEnumEnumMap, v),
        ),
        anchor: $checkedConvert(
          'anchor',
          (v) => v == null
              ? null
              : PublicAnchorProof.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicVerificationToJson(
  PublicVerification instance,
) => <String, dynamic>{
  'kind': _$PublicVerificationKindEnumEnumMap[instance.kind]!,
  'code': instance.code,
  'mediaType': _$MediaTypeEnumMap[instance.mediaType]!,
  'sizeBytes': instance.sizeBytes,
  'sha256': instance.sha256,
  'registeredAt': instance.registeredAt?.toIso8601String(),
  'ledger': instance.ledger.toJson(),
  'custodyEventCount': instance.custodyEventCount,
  'lastIntegrityCheck': instance.lastIntegrityCheck?.toJson(),
  'integrity': _$PublicVerificationIntegrityEnumEnumMap[instance.integrity]!,
  'anchor': instance.anchor?.toJson(),
};

const _$PublicVerificationKindEnumEnumMap = {
  PublicVerificationKindEnum.EVIDENCE: 'EVIDENCE',
};

const _$MediaTypeEnumMap = {
  MediaType.IMAGE: 'IMAGE',
  MediaType.VIDEO: 'VIDEO',
  MediaType.AUDIO: 'AUDIO',
  MediaType.DOCUMENT: 'DOCUMENT',
  MediaType.LOG: 'LOG',
  MediaType.IOT: 'IOT',
  MediaType.OTHER: 'OTHER',
};

const _$PublicVerificationIntegrityEnumEnumMap = {
  PublicVerificationIntegrityEnum.VERIFIED: 'VERIFIED',
  PublicVerificationIntegrityEnum.UNVERIFIED: 'UNVERIFIED',
  PublicVerificationIntegrityEnum.MISMATCH: 'MISMATCH',
  PublicVerificationIntegrityEnum.UNAVAILABLE: 'UNAVAILABLE',
};
