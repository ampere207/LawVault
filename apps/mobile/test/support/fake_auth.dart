import 'package:flutter_riverpod/misc.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/auth/data/token_store.dart';

final testUser = AuthUser(
  id: '0193a1b2-0000-7000-8000-000000000004',
  username: 'ravi.field',
  name: 'Ravi Kumar',
  org: OrgCode.POLICE,
  roles: [Role.FIELD_OFFICER],
);

TokenResponse tokens(String n) => TokenResponse(
  accessToken: 'access-$n',
  expiresIn: 900,
  user: testUser,
  refreshToken: 'refresh-$n',
);

/// Scripted [AuthRepository]: every call is recorded; behaviour is set per test.
class FakeAuthRepository implements AuthRepository {
  final calls = <String>[];
  LoginResponseStageEnum stage = LoginResponseStageEnum.MFA_VERIFY;
  Exception? loginError;
  Exception? verifyError;
  Exception? refreshError;
  int refreshCount = 0;

  @override
  Future<LoginResponse> login(String username, String password) async {
    calls.add('login $username');
    if (loginError case final e?) throw e;
    return LoginResponse(stage: stage, mfaToken: 'mfa-1');
  }

  @override
  Future<MfaEnrollResponse> enroll(String mfaToken) async {
    calls.add('enroll $mfaToken');
    return MfaEnrollResponse(
      otpauthUri: 'otpauth://totp/LawVault:ravi?secret=JBSWY3DPEHPK3PXP',
      secret: 'JBSWY3DPEHPK3PXP',
      issuer: 'LawVault',
      account: 'ravi.field',
    );
  }

  @override
  Future<TokenResponse> verify(String mfaToken, String code) async {
    calls.add('verify $mfaToken $code');
    if (verifyError case final e?) throw e;
    return tokens('1');
  }

  @override
  Future<TokenResponse> refresh(String refreshToken) async {
    calls.add('refresh $refreshToken');
    refreshCount++;
    await Future<void>.delayed(Duration.zero);
    if (refreshError case final e?) throw e;
    return tokens('${refreshCount + 1}');
  }

  @override
  Future<void> logout() async => calls.add('logout');
}

/// Overrides for a ProviderScope/Container: fake API, in-memory refresh token store.
List<Override> authOverrides(
  FakeAuthRepository repo,
  MemoryRefreshTokenStore store,
) => [
  authRepositoryProvider.overrideWithValue(repo),
  refreshTokenStoreProvider.overrideWithValue(store),
];
