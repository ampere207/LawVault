import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/failure_text.dart';
import 'package:lawvault_mobile/core/l10n.dart';
import 'package:lawvault_mobile/core/secure_capture/secure_capture.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// This phone's enrolment as the server sees it: null when not enrolled here.
typedef PhoneDevice = ({String id, Device? server, bool offline});

final FutureProvider<PhoneDevice?> phoneDeviceProvider =
    FutureProvider.autoDispose<PhoneDevice?>((ref) async {
      final userId = ref.watch(authControllerProvider).user?.id;
      if (userId == null) return null;
      final id = await ref.watch(deviceEnrolmentProvider).deviceId(userId);
      if (id == null) return null;
      try {
        final list = await ref.watch(apiProvider).getDevicesApi().listDevices();
        final server = list.data?.items.where((d) => d.id == id).firstOrNull;
        return (id: id, server: server, offline: false);
      } on Object {
        return (id: id, server: null, offline: true);
      }
    });

String _levelLabel(AppLocalizations t, String level) => switch (level) {
  'STRONGBOX' => t.deviceLevelStrongbox,
  'TEE' => t.deviceLevelTee,
  'SECURE_ENCLAVE' => t.deviceLevelEnclave,
  'SOFTWARE' => t.deviceLevelSoftware,
  _ => level,
};

/// "This phone" on Me: enrol the phone's signing key with a supervisor's code, or see its status (P2.1).
class DeviceTile extends ConsumerWidget {
  const DeviceTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    final t = context.l10n;
    final state = ref.watch(phoneDeviceProvider);
    final sub = LvType.bodyS.copyWith(color: lv.textSecondary);

    return state.when(
      loading: () => ListTile(
        leading: Icon(LucideIcons.smartphone, color: lv.textSecondary),
        title: Text(t.deviceChecking),
      ),
      error: (_, _) => ListTile(
        leading: Icon(LucideIcons.smartphone, color: lv.textSecondary),
        title: Text(t.deviceUnavailable),
        subtitle: Text(t.deviceUnavailableHint, style: sub),
        onTap: () => ref.invalidate(phoneDeviceProvider),
      ),
      data: (d) {
        if (d == null) {
          return ListTile(
            key: const ValueKey('enrol-phone'),
            leading: Icon(LucideIcons.smartphone, color: lv.textSecondary),
            title: Text(t.deviceEnrol),
            subtitle: Text(t.deviceEnrolHint, style: sub),
            trailing: Icon(LucideIcons.chevronRight, color: lv.textSecondary),
            onTap: () => _enrol(context, ref),
          );
        }
        final s = d.server;
        final revoked = s?.status == DeviceStatus.REVOKED;
        final title = d.offline
            ? t.deviceOfflineState
            : s == null
            ? t.deviceNotFound
            : revoked
            ? t.deviceRevoked
            : s.status == DeviceStatus.ACTIVE
            ? t.deviceActive
            : t.devicePending;
        return ListTile(
          leading: Icon(
            revoked || (s == null && !d.offline)
                ? LucideIcons.shieldOff
                : LucideIcons.shieldCheck,
            color: revoked ? lv.stateMismatch : lv.stateVerified,
          ),
          title: Text(title),
          subtitle: Text(
            [
              if (s != null) _levelLabel(t, s.securityLevel.value),
              if (s?.revokedReason != null) t.deviceReason(s!.revokedReason!),
              if (revoked || (s == null && !d.offline)) t.deviceTapReenrol,
            ].join('\n'),
            style: sub,
          ),
          onTap: revoked || (s == null && !d.offline)
              ? () => _enrol(context, ref)
              : null,
        );
      },
    );
  }

  Future<void> _enrol(BuildContext context, WidgetRef ref) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _CodeDialog(),
    );
    if (code == null || code.trim().isEmpty || !context.mounted) return;
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final t = context.l10n;
    final os = '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
    try {
      final device = await ref
          .read(deviceEnrolmentProvider)
          .enrol(
            userId: user.id,
            code: code,
            platform: Platform.isIOS ? 'IOS' : 'ANDROID',
            model: os.length > 120 ? os.substring(0, 120) : os,
          );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            device.status == DeviceStatus.ACTIVE
                ? t.deviceEnrolledActive
                : t.deviceEnrolledPending,
          ),
        ),
      );
    } on PlatformException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(t.deviceKeyFailed(e.code))),
      );
    } on Object catch (e) {
      final f = CaptureFailure.from(e);
      messenger.showSnackBar(
        SnackBar(content: Text(failureText(t, f.code, f.message))),
      );
    }
    ref.invalidate(phoneDeviceProvider);
  }
}

class _CodeDialog extends StatefulWidget {
  const _CodeDialog();

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return AlertDialog(
      title: Text(t.deviceEnrol),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: LvSpace.s3,
        children: [
          Text(t.deviceCodeIntro),
          TextField(
            key: const ValueKey('enrol-code'),
            controller: _c,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: t.deviceCodeLabel),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _c.text),
          child: Text(t.deviceEnrolButton),
        ),
      ],
    );
  }
}
