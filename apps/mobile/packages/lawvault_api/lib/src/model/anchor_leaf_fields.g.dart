// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anchor_leaf_fields.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnchorLeafFieldsCWProxy {
  AnchorLeafFields txId(String txId);

  AnchorLeafFields blockNumber(int? blockNumber);

  AnchorLeafFields eventType(String eventType);

  AnchorLeafFields evidenceId(String evidenceId);

  AnchorLeafFields seq(int seq);

  AnchorLeafFields sha256(String? sha256);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorLeafFields(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorLeafFields(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorLeafFields call({
    String txId,
    int? blockNumber,
    String eventType,
    String evidenceId,
    int seq,
    String? sha256,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnchorLeafFields.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnchorLeafFields.copyWith.fieldName(...)`
class _$AnchorLeafFieldsCWProxyImpl implements _$AnchorLeafFieldsCWProxy {
  const _$AnchorLeafFieldsCWProxyImpl(this._value);

  final AnchorLeafFields _value;

  @override
  AnchorLeafFields txId(String txId) => this(txId: txId);

  @override
  AnchorLeafFields blockNumber(int? blockNumber) =>
      this(blockNumber: blockNumber);

  @override
  AnchorLeafFields eventType(String eventType) => this(eventType: eventType);

  @override
  AnchorLeafFields evidenceId(String evidenceId) =>
      this(evidenceId: evidenceId);

  @override
  AnchorLeafFields seq(int seq) => this(seq: seq);

  @override
  AnchorLeafFields sha256(String? sha256) => this(sha256: sha256);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnchorLeafFields(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnchorLeafFields(...).copyWith(id: 12, name: "My name")
  /// ````
  AnchorLeafFields call({
    Object? txId = const $CopyWithPlaceholder(),
    Object? blockNumber = const $CopyWithPlaceholder(),
    Object? eventType = const $CopyWithPlaceholder(),
    Object? evidenceId = const $CopyWithPlaceholder(),
    Object? seq = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
  }) {
    return AnchorLeafFields(
      txId: txId == const $CopyWithPlaceholder()
          ? _value.txId
          // ignore: cast_nullable_to_non_nullable
          : txId as String,
      blockNumber: blockNumber == const $CopyWithPlaceholder()
          ? _value.blockNumber
          // ignore: cast_nullable_to_non_nullable
          : blockNumber as int?,
      eventType: eventType == const $CopyWithPlaceholder()
          ? _value.eventType
          // ignore: cast_nullable_to_non_nullable
          : eventType as String,
      evidenceId: evidenceId == const $CopyWithPlaceholder()
          ? _value.evidenceId
          // ignore: cast_nullable_to_non_nullable
          : evidenceId as String,
      seq: seq == const $CopyWithPlaceholder()
          ? _value.seq
          // ignore: cast_nullable_to_non_nullable
          : seq as int,
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String?,
    );
  }
}

extension $AnchorLeafFieldsCopyWith on AnchorLeafFields {
  /// Returns a callable class that can be used as follows: `instanceOfAnchorLeafFields.copyWith(...)` or like so:`instanceOfAnchorLeafFields.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnchorLeafFieldsCWProxy get copyWith => _$AnchorLeafFieldsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnchorLeafFields _$AnchorLeafFieldsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnchorLeafFields', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'txId',
          'blockNumber',
          'eventType',
          'evidenceId',
          'seq',
        ],
      );
      final val = AnchorLeafFields(
        txId: $checkedConvert('txId', (v) => v as String),
        blockNumber: $checkedConvert(
          'blockNumber',
          (v) => (v as num?)?.toInt(),
        ),
        eventType: $checkedConvert('eventType', (v) => v as String),
        evidenceId: $checkedConvert('evidenceId', (v) => v as String),
        seq: $checkedConvert('seq', (v) => (v as num).toInt()),
        sha256: $checkedConvert('sha256', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AnchorLeafFieldsToJson(AnchorLeafFields instance) =>
    <String, dynamic>{
      'txId': instance.txId,
      'blockNumber': instance.blockNumber,
      'eventType': instance.eventType,
      'evidenceId': instance.evidenceId,
      'seq': instance.seq,
      'sha256': ?instance.sha256,
    };
