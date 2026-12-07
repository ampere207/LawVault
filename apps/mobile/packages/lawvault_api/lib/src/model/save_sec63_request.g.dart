// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_sec63_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SaveSec63RequestCWProxy {
  SaveSec63Request fields(Sec63Values fields);

  SaveSec63Request status(Sec63Status status);

  SaveSec63Request baseVersion(int baseVersion);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SaveSec63Request(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SaveSec63Request(...).copyWith(id: 12, name: "My name")
  /// ````
  SaveSec63Request call({
    Sec63Values fields,
    Sec63Status status,
    int baseVersion,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfSaveSec63Request.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfSaveSec63Request.copyWith.fieldName(...)`
class _$SaveSec63RequestCWProxyImpl implements _$SaveSec63RequestCWProxy {
  const _$SaveSec63RequestCWProxyImpl(this._value);

  final SaveSec63Request _value;

  @override
  SaveSec63Request fields(Sec63Values fields) => this(fields: fields);

  @override
  SaveSec63Request status(Sec63Status status) => this(status: status);

  @override
  SaveSec63Request baseVersion(int baseVersion) =>
      this(baseVersion: baseVersion);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `SaveSec63Request(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// SaveSec63Request(...).copyWith(id: 12, name: "My name")
  /// ````
  SaveSec63Request call({
    Object? fields = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? baseVersion = const $CopyWithPlaceholder(),
  }) {
    return SaveSec63Request(
      fields: fields == const $CopyWithPlaceholder()
          ? _value.fields
          // ignore: cast_nullable_to_non_nullable
          : fields as Sec63Values,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as Sec63Status,
      baseVersion: baseVersion == const $CopyWithPlaceholder()
          ? _value.baseVersion
          // ignore: cast_nullable_to_non_nullable
          : baseVersion as int,
    );
  }
}

extension $SaveSec63RequestCopyWith on SaveSec63Request {
  /// Returns a callable class that can be used as follows: `instanceOfSaveSec63Request.copyWith(...)` or like so:`instanceOfSaveSec63Request.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SaveSec63RequestCWProxy get copyWith => _$SaveSec63RequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaveSec63Request _$SaveSec63RequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaveSec63Request', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['fields', 'status', 'baseVersion']);
      final val = SaveSec63Request(
        fields: $checkedConvert(
          'fields',
          (v) => Sec63Values.fromJson(v as Map<String, dynamic>),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$Sec63StatusEnumMap, v),
        ),
        baseVersion: $checkedConvert('baseVersion', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$SaveSec63RequestToJson(SaveSec63Request instance) =>
    <String, dynamic>{
      'fields': instance.fields.toJson(),
      'status': _$Sec63StatusEnumMap[instance.status]!,
      'baseVersion': instance.baseVersion,
    };

const _$Sec63StatusEnumMap = {
  Sec63Status.DRAFT: 'DRAFT',
  Sec63Status.FINAL: 'FINAL',
};
