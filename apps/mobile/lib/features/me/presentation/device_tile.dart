import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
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

const _levelLabel = {
  'STRONGBOX': 'StrongBox hardware key',
  'TEE': 'Trusted-environment hardware key',
  'SECURE_ENCLAVE': 'Secure Enclave key',
  'SOFTWARE': 'Software key (development only)',
};

/// "This phone" on Me: enrol the phone's signing key with a supervisor's code, or see its status (P2.1).
class DeviceTile extends ConsumerWidget {
  const DeviceTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    final state = ref.watch(phoneDeviceProvider);
    final sub = LvType.bodyS.copyWith(color: lv.textSecondary);

    return state.when(
      loading: () => ListTile(
        leading: Icon(LucideIcons.smartphone, color: lv.textSecondary),
        title: const Text('Checking this phone…'),
      ),
      error: (_, _) => ListTile(
        leading: Icon(LucideIcons.smartphone, color: lv.textSecondary),
        title: const Text('Phone status unavailable'),
        subtitle: Text('Pull to refresh or try again later.', style: sub),
        onTap: () => ref.invalidate(phoneDeviceProvider),
      ),
      data: (d) {
        if (d == null) {
          return ListTile(
            key: const ValueKey('enrol-phone'),
            leading: Icon(LucideIcons.smartphone, color: lv.textSecondary),
            title: const Text('Enrol this phone'),
            subtitle: Text(
              'Captures are then signed on this phone. You need a code from your supervisor.',
              style: sub,
            ),
            trailing: Icon(LucideIcons.chevronRight, color: lv.textSecondary),
            onTap: () => _enrol(context, ref),
          );
        }
        final s = d.server;
        final revoked = s?.status == DeviceStatus.REVOKED;
        final title = d.offline
            ? 'Enrolled (offline: status not checked)'
            : s == null
            ? 'Enrolment not found on the server'
            : revoked
            ? 'Revoked: captures from this phone are refused'
            : s.status == DeviceStatus.ACTIVE
            ? 'Enrolled: captures are signed'
            : 'Enrolled: waiting for the ledger';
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
              if (s != null)
                _levelLabel[s.securityLevel.value] ?? s.securityLevel.value,
              if (s?.revokedReason != null) 'Reason: ${s!.revokedReason}',
              if (revoked || (s == null && !d.offline)) 'Tap to enrol again.',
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
                ? 'Phone enrolled. New captures are signed on this phone.'
                : 'Phone enrolled; the ledger will confirm it shortly.',
          ),
        ),
      );
    } on PlatformException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'This phone could not create a signing key (${e.code}).',
          ),
        ),
      );
    } on Object catch (e) {
      final f = CaptureFailure.from(e);
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (f.code) {
            'ENROLL_CODE_INVALID' =>
              'That code is not valid. Codes are single use and expire; ask for a new one.',
            'KEY_INVALID' => 'The server did not accept this phone’s key.',
            _ => f.message,
          }),
        ),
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
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Enrol this phone'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: LvSpace.s3,
      children: [
        const Text(
          'Enter the one-time code from your supervisor. A signing key is created inside this phone’s secure '
          'hardware; it never leaves the phone.',
        ),
        TextField(
          key: const ValueKey('enrol-code'),
          controller: _c,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Code (XXXX-XXXX)'),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _c.text),
        child: const Text('Enrol'),
      ),
    ],
  );
}
