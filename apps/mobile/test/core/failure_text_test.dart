import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/core/failure_text.dart';
import 'package:lawvault_mobile/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final hi = lookupAppLocalizations(const Locale('hi'));
  final kn = lookupAppLocalizations(const Locale('kn'));

  test(
    'known codes are translated; English matches the data layer wording',
    () {
      expect(
        failureText(en, 'CASE_CLOSED', 'x'),
        'This case is closed, so evidence cannot be added.',
      );
      expect(failureText(hi, 'CASE_CLOSED', 'x'), hi.errCaseClosed);
      expect(failureText(kn, 'OFFLINE', 'x'), kn.errOffline);
      expect(failureText(hi, 'HTTP_503', 'x'), hi.errServer);
      expect(failureText(kn, 'HTTP_403', 'x'), kn.errForbidden);
    },
  );

  test('an unknown code keeps the English fallback rather than guessing', () {
    expect(
      failureText(hi, 'SCOPE_TOKEN_EXPIRED', 'Copilot failed.'),
      'Copilot failed.',
    );
    expect(failureText(kn, null, 'Something.'), 'Something.');
  });

  test(
    'every hi and kn error text differs from English (nothing left untranslated)',
    () {
      for (final code in [
        'OFFLINE',
        'UNKNOWN',
        'INVALID_CREDENTIALS',
        'MFA_INVALID',
        'HASH_MISMATCH',
        'DEVICE_NOT_TRUSTED',
        'NO_KEY',
        'FAILED',
        'ENROLL_CODE_INVALID',
      ]) {
        final e = failureText(en, code, '');
        expect(failureText(hi, code, ''), isNot(e), reason: 'hi $code');
        expect(failureText(kn, code, ''), isNot(e), reason: 'kn $code');
      }
    },
  );
}
