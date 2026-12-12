import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/components/brand_mark.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/failure_text.dart';
import 'package:lawvault_mobile/core/l10n.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _Step { credentials, verify, enroll }

/// Password → TOTP (enrolment on first sign-in) → session. The router leaves this screen once the auth
/// controller reports a confirmed session.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  _Step _step = _Step.credentials;
  String? _mfaToken;
  MfaEnrollResponse? _enrollment;
  String? _error;
  var _busy = false;
  var _showFieldErrors = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  AuthController get _auth => ref.read(authControllerProvider.notifier);

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on Object catch (e) {
      final f = AuthFailure.from(e);
      if (!mounted) return;
      setState(() {
        _error = failureText(context.l10n, f.code, f.message);
        if (f.restartsSignIn) {
          _step = _Step.credentials;
          _password.clear();
        }
        _code.clear();
        if (_step == _Step.credentials) _password.clear();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submitCredentials() {
    if (_username.text.trim().length < 3 || _password.text.isEmpty) {
      setState(() => _showFieldErrors = true);
      return;
    }
    unawaited(
      _run(() async {
        final r = await _auth.login(_username.text.trim(), _password.text);
        if (r.stage == LoginResponseStageEnum.MFA_VERIFY) {
          setState(() {
            _mfaToken = r.mfaToken;
            _step = _Step.verify;
            _showFieldErrors = false;
          });
          return;
        }
        final enrollment = await _auth.enroll(r.mfaToken);
        setState(() {
          _mfaToken = r.mfaToken;
          _enrollment = enrollment;
          _step = _Step.enroll;
          _showFieldErrors = false;
        });
      }),
    );
  }

  void _submitCode() {
    final code = _code.text.replaceAll(RegExp(r'\D'), '');
    final token = _mfaToken;
    if (code.length != 6 || token == null) {
      setState(() => _showFieldErrors = true);
      return;
    }
    unawaited(_run(() => _auth.verify(token, code)));
  }

  void _restart() => setState(() {
    _step = _Step.credentials;
    _error = null;
    _mfaToken = null;
    _enrollment = null;
    _password.clear();
    _code.clear();
    _showFieldErrors = false;
  });

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final t = context.l10n;
    return Scaffold(
      backgroundColor: lv.bgBase,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LvSpace.s6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: LvSpace.s4,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: BrandMark(),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: LvSpace.s2,
                      children: [
                        Text(
                          _step == _Step.enroll
                              ? t.signInEnrollTitle
                              : t.signInTitle,
                          style: LvType.displayL.copyWith(
                            color: lv.textPrimary,
                          ),
                        ),
                        Text(
                          switch (_step) {
                            _Step.credentials => t.signInCredentialsHint,
                            _Step.verify => t.signInVerifyHint,
                            _Step.enroll => t.signInEnrollHint,
                          },
                          style: LvType.body.copyWith(color: lv.textSecondary),
                        ),
                      ],
                    ),
                    if (_error != null) _ErrorBanner(message: _error!),
                    ...switch (_step) {
                      _Step.credentials => _credentialFields(t),
                      _ => _codeFields(lv, t),
                    },
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _credentialFields(AppLocalizations t) => [
    TextField(
      key: const ValueKey('username'),
      controller: _username,
      enabled: !_busy,
      autocorrect: false,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.username],
      decoration: InputDecoration(
        labelText: t.signInUsername,
        errorText: _showFieldErrors && _username.text.trim().length < 3
            ? t.signInUsernameMissing
            : null,
      ),
    ),
    TextField(
      key: const ValueKey('password'),
      controller: _password,
      enabled: !_busy,
      obscureText: true,
      autofillHints: const [AutofillHints.password],
      onSubmitted: (_) => _submitCredentials(),
      decoration: InputDecoration(
        labelText: t.signInPassword,
        errorText: _showFieldErrors && _password.text.isEmpty
            ? t.signInPasswordMissing
            : null,
      ),
    ),
    FilledButton(
      onPressed: _busy ? null : _submitCredentials,
      child: Text(_busy ? t.signInChecking : t.signInContinue),
    ),
  ];

  List<Widget> _codeFields(LvColors lv, AppLocalizations t) => [
    if (_enrollment case final e?) _EnrollKey(enrollment: e),
    TextField(
      key: const ValueKey('otp'),
      controller: _code,
      enabled: !_busy,
      autofocus: true,
      keyboardType: TextInputType.number,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      textAlign: TextAlign.center,
      style: LvType.title.copyWith(
        fontFamily: LvFonts.mono,
        letterSpacing: 8,
        color: lv.textPrimary,
      ),
      onSubmitted: (_) => _submitCode(),
      decoration: InputDecoration(
        labelText: t.signInCode,
        prefixIcon: Icon(LucideIcons.keyRound, color: lv.textSecondary),
        errorText:
            _showFieldErrors &&
                _code.text.replaceAll(RegExp(r'\D'), '').length != 6
            ? t.signInCodeMissing
            : null,
      ),
    ),
    FilledButton(
      onPressed: _busy ? null : _submitCode,
      child: Text(
        _busy
            ? t.signInVerifying
            : _step == _Step.enroll
            ? t.signInFinishSetup
            : t.signInTitle,
      ),
    ),
    TextButton(
      onPressed: _busy ? null : _restart,
      child: Text(t.signInOtherAccount),
    ),
  ];
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(LvSpace.s3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(LvRadius.rInput),
          border: Border.all(color: lv.stateMismatch),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: LvSpace.s2,
          children: [
            Icon(LucideIcons.triangleAlert, size: 18, color: lv.stateMismatch),
            Expanded(
              child: Text(
                message,
                style: LvType.bodyS.copyWith(color: lv.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The TOTP key to type or paste into an authenticator app on this phone (a QR code can't be scanned by
/// the same device that shows it).
class _EnrollKey extends StatelessWidget {
  const _EnrollKey({required this.enrollment});

  final MfaEnrollResponse enrollment;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Container(
      padding: const EdgeInsets.all(LvSpace.s4),
      decoration: BoxDecoration(
        color: lv.bgSunken,
        borderRadius: BorderRadius.circular(LvRadius.rCard),
        border: Border.all(color: lv.lineSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: LvSpace.s2,
        children: [
          Text(
            '${enrollment.issuer} · ${enrollment.account}',
            style: LvType.caption.copyWith(color: lv.textSecondary),
          ),
          SelectableText(
            enrollment.secret,
            style: LvType.mono.copyWith(color: lv.textPrimary),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: enrollment.secret));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.l10n.signInKeyCopied)),
                  );
                }
              },
              icon: const Icon(LucideIcons.copy, size: 18),
              label: Text(context.l10n.signInCopyKey),
            ),
          ),
        ],
      ),
    );
  }
}
