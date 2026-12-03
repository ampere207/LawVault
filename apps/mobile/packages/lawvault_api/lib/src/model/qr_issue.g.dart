// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qr_issue.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QrIssueCWProxy {
  QrIssue token(String token);

  QrIssue url(String url);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QrIssue(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QrIssue(...).copyWith(id: 12, name: "My name")
  /// ````
  QrIssue call({String token, String url});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQrIssue.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQrIssue.copyWith.fieldName(...)`
class _$QrIssueCWProxyImpl implements _$QrIssueCWProxy {
  const _$QrIssueCWProxyImpl(this._value);

  final QrIssue _value;

  @override
  QrIssue token(String token) => this(token: token);

  @override
  QrIssue url(String url) => this(url: url);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `QrIssue(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// QrIssue(...).copyWith(id: 12, name: "My name")
  /// ````
  QrIssue call({
    Object? token = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
  }) {
    return QrIssue(
      token: token == const $CopyWithPlaceholder()
          ? _value.token
          // ignore: cast_nullable_to_non_nullable
          : token as String,
      url: url == const $CopyWithPlaceholder()
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String,
    );
  }
}

extension $QrIssueCopyWith on QrIssue {
  /// Returns a callable class that can be used as follows: `instanceOfQrIssue.copyWith(...)` or like so:`instanceOfQrIssue.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QrIssueCWProxy get copyWith => _$QrIssueCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QrIssue _$QrIssueFromJson(Map<String, dynamic> json) =>
    $checkedCreate('QrIssue', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['token', 'url']);
      final val = QrIssue(
        token: $checkedConvert('token', (v) => v as String),
        url: $checkedConvert('url', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$QrIssueToJson(QrIssue instance) => <String, dynamic>{
  'token': instance.token,
  'url': instance.url,
};
