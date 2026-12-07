// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'complete_task_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CompleteTaskRequestCWProxy {
  CompleteTaskRequest evidenceIds(List<String>? evidenceIds);

  CompleteTaskRequest note(String? note);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CompleteTaskRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CompleteTaskRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CompleteTaskRequest call({List<String>? evidenceIds, String? note});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCompleteTaskRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCompleteTaskRequest.copyWith.fieldName(...)`
class _$CompleteTaskRequestCWProxyImpl implements _$CompleteTaskRequestCWProxy {
  const _$CompleteTaskRequestCWProxyImpl(this._value);

  final CompleteTaskRequest _value;

  @override
  CompleteTaskRequest evidenceIds(List<String>? evidenceIds) =>
      this(evidenceIds: evidenceIds);

  @override
  CompleteTaskRequest note(String? note) => this(note: note);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CompleteTaskRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CompleteTaskRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CompleteTaskRequest call({
    Object? evidenceIds = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return CompleteTaskRequest(
      evidenceIds: evidenceIds == const $CopyWithPlaceholder()
          ? _value.evidenceIds
          // ignore: cast_nullable_to_non_nullable
          : evidenceIds as List<String>?,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $CompleteTaskRequestCopyWith on CompleteTaskRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCompleteTaskRequest.copyWith(...)` or like so:`instanceOfCompleteTaskRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CompleteTaskRequestCWProxy get copyWith =>
      _$CompleteTaskRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CompleteTaskRequest _$CompleteTaskRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CompleteTaskRequest', json, ($checkedConvert) {
      final val = CompleteTaskRequest(
        evidenceIds: $checkedConvert(
          'evidenceIds',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        note: $checkedConvert('note', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CompleteTaskRequestToJson(
  CompleteTaskRequest instance,
) => <String, dynamic>{
  'evidenceIds': ?instance.evidenceIds,
  'note': ?instance.note,
};
