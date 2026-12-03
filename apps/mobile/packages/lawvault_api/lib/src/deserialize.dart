import 'package:lawvault_api/src/model/audit_chain_report.dart';
import 'package:lawvault_api/src/model/audit_event.dart';
import 'package:lawvault_api/src/model/audit_page.dart';
import 'package:lawvault_api/src/model/auth_user.dart';
import 'package:lawvault_api/src/model/create_user_request.dart';
import 'package:lawvault_api/src/model/login_request.dart';
import 'package:lawvault_api/src/model/login_response.dart';
import 'package:lawvault_api/src/model/mfa_enroll_request.dart';
import 'package:lawvault_api/src/model/mfa_enroll_response.dart';
import 'package:lawvault_api/src/model/mfa_verify_request.dart';
import 'package:lawvault_api/src/model/problem.dart';
import 'package:lawvault_api/src/model/refresh_request.dart';
import 'package:lawvault_api/src/model/revoke_sessions_response.dart';
import 'package:lawvault_api/src/model/token_response.dart';
import 'package:lawvault_api/src/model/update_user_request.dart';
import 'package:lawvault_api/src/model/user_list.dart';
import 'package:lawvault_api/src/model/user_summary.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

ReturnType deserialize<ReturnType, BaseType>(
  dynamic value,
  String targetType, {
  bool growable = true,
}) {
  switch (targetType) {
    case 'String':
      return '$value' as ReturnType;
    case 'int':
      return (value is int ? value : int.parse('$value')) as ReturnType;
    case 'bool':
      if (value is bool) {
        return value as ReturnType;
      }
      final valueString = '$value'.toLowerCase();
      return (valueString == 'true' || valueString == '1') as ReturnType;
    case 'double':
      return (value is double ? value : double.parse('$value')) as ReturnType;
    case 'AuditChainReport':
      return AuditChainReport.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuditEvent':
      return AuditEvent.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AuditPage':
      return AuditPage.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AuthUser':
      return AuthUser.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CreateUserRequest':
      return CreateUserRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoginRequest':
      return LoginRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LoginResponse':
      return LoginResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MfaEnrollRequest':
      return MfaEnrollRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MfaEnrollResponse':
      return MfaEnrollResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MfaVerifyRequest':
      return MfaVerifyRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'OrgCode':
    case 'Problem':
      return Problem.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RefreshRequest':
      return RefreshRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RevokeSessionsResponse':
      return RevokeSessionsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Role':
    case 'TokenResponse':
      return TokenResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateUserRequest':
      return UpdateUserRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UserList':
      return UserList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'UserStatus':
    case 'UserSummary':
      return UserSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
    default:
      RegExpMatch? match;

      if (value is List && (match = _regList.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toList(growable: growable)
            as ReturnType;
      }
      if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toSet()
            as ReturnType;
      }
      if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
        targetType = match![1]!.trim(); // ignore: parameter_assignments
        return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map(
                (dynamic v) => deserialize<BaseType, BaseType>(
                  v,
                  targetType,
                  growable: growable,
                ),
              ),
            )
            as ReturnType;
      }
      break;
  }
  throw Exception('Cannot deserialize');
}
