// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ask_copilot.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AskCopilotCWProxy {
  AskCopilot question(String question);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AskCopilot(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AskCopilot(...).copyWith(id: 12, name: "My name")
  /// ````
  AskCopilot call({String question});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAskCopilot.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAskCopilot.copyWith.fieldName(...)`
class _$AskCopilotCWProxyImpl implements _$AskCopilotCWProxy {
  const _$AskCopilotCWProxyImpl(this._value);

  final AskCopilot _value;

  @override
  AskCopilot question(String question) => this(question: question);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AskCopilot(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AskCopilot(...).copyWith(id: 12, name: "My name")
  /// ````
  AskCopilot call({Object? question = const $CopyWithPlaceholder()}) {
    return AskCopilot(
      question: question == const $CopyWithPlaceholder()
          ? _value.question
          // ignore: cast_nullable_to_non_nullable
          : question as String,
    );
  }
}

extension $AskCopilotCopyWith on AskCopilot {
  /// Returns a callable class that can be used as follows: `instanceOfAskCopilot.copyWith(...)` or like so:`instanceOfAskCopilot.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AskCopilotCWProxy get copyWith => _$AskCopilotCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AskCopilot _$AskCopilotFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AskCopilot', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['question']);
      final val = AskCopilot(
        question: $checkedConvert('question', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AskCopilotToJson(AskCopilot instance) =>
    <String, dynamic>{'question': instance.question};
