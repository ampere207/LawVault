import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:lawvault_mobile/app/router.dart';
import 'package:lawvault_mobile/app/theme_mode.dart';
import 'package:lawvault_mobile/core/design_system/components/brand_mark.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/me/presentation/device_tile.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Scope note — must appear on the About screen (spec §1.3).
const scopeNote =
    'LawVault is an investigation-support system. It can preserve records and surface leads, but it cannot by '
    'itself prove that evidence was truthful at collection or guarantee legal admissibility. AI outputs are leads '
    'for human review. Legal references are review aids, not legal advice.';

const _orgLabel = {'POLICE': 'Police', 'FSL': 'FSL', 'COURT': 'Court'};
const _roleLabel = {
  'FIELD_OFFICER': 'Field officer',
  'INVESTIGATOR': 'Investigator',
  'FORENSIC_ANALYST': 'Forensic analyst',
  'SUPERVISOR': 'Supervisor',
  'LEGAL_REVIEWER': 'Legal reviewer',
  'SYSTEM_ADMIN': 'System admin',
};

class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    final mode = ref.watch(appThemeModeProvider);
    final config = ref.watch(appConfigProvider);
    final user = ref.watch(authControllerProvider).user;

    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.fromLTRB(LvSpace.s6, LvSpace.s6, LvSpace.s6, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LvSpace.s2,
        children: [
          Text(
            title.toUpperCase(),
            style: LvType.caption.copyWith(
              color: lv.textSecondary,
              letterSpacing: 1.1,
            ),
          ),
          // A Material surface (not a coloured box) so ListTile ink ripples stay visible.
          Material(
            color: lv.bgRaised,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(LvRadius.rCard),
              side: BorderSide(color: lv.lineSubtle),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: LvSpace.s8),
      children: [
        const ScreenHeader(eyebrow: 'Account', title: 'Me'),
        section('Profile', [
          ListTile(
            leading: Icon(LucideIcons.userRound, color: lv.textSecondary),
            title: Text(user?.name ?? 'Signed out'),
            subtitle: user == null
                ? null
                : Text(
                    '${user.username} · ${_orgLabel[user.org.value] ?? user.org.value}\n'
                    '${user.roles.map((r) => _roleLabel[r.value] ?? r.value).join(', ')}',
                    style: LvType.bodyS.copyWith(color: lv.textSecondary),
                  ),
            isThreeLine: user != null,
          ),
          ListTile(
            key: const ValueKey('sign-out'),
            leading: Icon(LucideIcons.logOut, color: lv.textSecondary),
            title: const Text('Sign out'),
            subtitle: Text(
              'Ends this session. Captures still waiting to upload stay on this phone.',
              style: LvType.bodyS.copyWith(color: lv.textSecondary),
            ),
            onTap: () async {
              final confirmed = await ref
                  .read(authControllerProvider.notifier)
                  .signOut();
              if (!confirmed && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Signed out on this phone. The server could not be reached, so the session ends when it expires.',
                    ),
                  ),
                );
              }
            },
          ),
        ]),
        section('This phone', const [DeviceTile()]),
        section('Appearance', [
          SwitchListTile(
            secondary: Icon(LucideIcons.moon, color: lv.textSecondary),
            title: const Text('Dark theme'),
            subtitle: Text(
              mode == ThemeMode.dark
                  ? 'Midnight Ledger'
                  : 'Paper Record (light)',
              style: LvType.bodyS.copyWith(color: lv.textSecondary),
            ),
            value: mode == ThemeMode.dark,
            onChanged: (_) => ref.read(appThemeModeProvider.notifier).toggle(),
          ),
        ]),
        if (user != null &&
            user.roles.any(
              (r) => r.value == 'SUPERVISOR' || r.value == 'SYSTEM_ADMIN',
            ))
          section('Oversight', [
            ListTile(
              key: const ValueKey('alerts'),
              leading: Icon(LucideIcons.bell, color: lv.brandBrass),
              title: const Text('Alerts'),
              subtitle: Text(
                'Integrity, storage and access alerts',
                style: LvType.bodyS.copyWith(color: lv.textSecondary),
              ),
              trailing: Icon(LucideIcons.chevronRight, color: lv.textSecondary),
              onTap: () => context.push(Routes.alerts),
            ),
          ]),
        section('Reference', [
          ListTile(
            leading: Icon(LucideIcons.scale, color: lv.brandBrass),
            title: const Text('Legal quick reference'),
            subtitle: Text(
              'Search BNS, BNSS and BSA sections',
              style: LvType.bodyS.copyWith(color: lv.textSecondary),
            ),
            trailing: Icon(LucideIcons.chevronRight, color: lv.textSecondary),
            onTap: () => context.push(Routes.legal),
          ),
        ]),
        if (config.devRoutes)
          section('Developer', [
            ListTile(
              leading: Icon(LucideIcons.layers, color: lv.brandBrass),
              title: const Text('Design system gallery'),
              subtitle: Text(
                'Signature components, both themes',
                style: LvType.bodyS.copyWith(color: lv.textSecondary),
              ),
              trailing: Icon(LucideIcons.chevronRight, color: lv.textSecondary),
              onTap: () => context.push(Routes.gallery),
            ),
          ]),
        section('About', [
          Padding(
            padding: const EdgeInsets.all(LvSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LvSpace.s3,
              children: [
                const BrandMark(),
                Text(
                  scopeNote,
                  style: LvType.bodyS.copyWith(color: lv.textSecondary),
                ),
                Text(
                  'Version 0.1.0 · ${config.flavor.name} build',
                  style: LvType.caption.copyWith(
                    fontFamily: LvFonts.mono,
                    color: lv.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }
}
