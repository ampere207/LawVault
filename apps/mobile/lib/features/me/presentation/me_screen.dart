import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lawvault_mobile/app/app_locale.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:lawvault_mobile/app/router.dart';
import 'package:lawvault_mobile/app/theme_mode.dart';
import 'package:lawvault_mobile/core/design_system/components/brand_mark.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/l10n.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/me/presentation/device_tile.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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
    final t = context.l10n;
    final mode = ref.watch(appThemeModeProvider);
    final locale = ref.watch(appLocaleProvider);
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
        ScreenHeader(eyebrow: t.meEyebrow, title: t.meTitle),
        section(t.meProfile, [
          ListTile(
            leading: Icon(LucideIcons.userRound, color: lv.textSecondary),
            title: Text(user?.name ?? t.meSignedOut),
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
            title: Text(t.meSignOut),
            subtitle: Text(
              t.meSignOutHint,
              style: LvType.bodyS.copyWith(color: lv.textSecondary),
            ),
            onTap: () async {
              final confirmed = await ref
                  .read(authControllerProvider.notifier)
                  .signOut();
              if (!confirmed && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.meSignedOutOffline)),
                );
              }
            },
          ),
        ]),
        section(t.meThisPhone, const [DeviceTile()]),
        section(t.meAppearance, [
          SwitchListTile(
            secondary: Icon(LucideIcons.moon, color: lv.textSecondary),
            title: Text(t.meDarkTheme),
            subtitle: Text(
              mode == ThemeMode.dark ? t.meThemeDark : t.meThemeLight,
              style: LvType.bodyS.copyWith(color: lv.textSecondary),
            ),
            value: mode == ThemeMode.dark,
            onChanged: (_) => ref.read(appThemeModeProvider.notifier).toggle(),
          ),
        ]),
        section(t.meLanguage, [
          for (final l in appLanguages)
            ListTile(
              key: ValueKey('lang-${l.locale.languageCode}'),
              leading: Icon(LucideIcons.languages, color: lv.textSecondary),
              title: Text(l.name),
              subtitle: l.draft
                  ? Text(
                      t.meLanguageDraft,
                      style: LvType.bodyS.copyWith(color: lv.textSecondary),
                    )
                  : null,
              selected: locale == l.locale,
              trailing: locale == l.locale
                  ? Icon(LucideIcons.check, color: lv.brandBrass)
                  : null,
              onTap: () =>
                  ref.read(appLocaleProvider.notifier).locale = l.locale,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              LvSpace.s4,
              0,
              LvSpace.s4,
              LvSpace.s4,
            ),
            child: Text(
              t.meLanguageDraftNote,
              style: LvType.caption.copyWith(color: lv.textSecondary),
            ),
          ),
        ]),
        if (user != null &&
            user.roles.any(
              // Case leads (investigators) receive the alerts of their cases too.
              (r) =>
                  r.value == 'SUPERVISOR' ||
                  r.value == 'SYSTEM_ADMIN' ||
                  r.value == 'INVESTIGATOR',
            ))
          section(t.meOversight, [
            ListTile(
              key: const ValueKey('alerts'),
              leading: Icon(LucideIcons.bell, color: lv.brandBrass),
              title: Text(t.meAlerts),
              subtitle: Text(
                t.meAlertsHint,
                style: LvType.bodyS.copyWith(color: lv.textSecondary),
              ),
              trailing: Icon(LucideIcons.chevronRight, color: lv.textSecondary),
              onTap: () => context.push(Routes.alerts),
            ),
          ]),
        section(t.meReference, [
          ListTile(
            leading: Icon(LucideIcons.scale, color: lv.brandBrass),
            title: Text(t.meLegal),
            subtitle: Text(
              t.meLegalHint,
              style: LvType.bodyS.copyWith(color: lv.textSecondary),
            ),
            trailing: Icon(LucideIcons.chevronRight, color: lv.textSecondary),
            onTap: () => context.push(Routes.legal),
          ),
        ]),
        if (config.devRoutes)
          section(t.meDeveloper, [
            ListTile(
              leading: Icon(LucideIcons.layers, color: lv.brandBrass),
              title: Text(t.meGallery),
              subtitle: Text(
                t.meGalleryHint,
                style: LvType.bodyS.copyWith(color: lv.textSecondary),
              ),
              trailing: Icon(LucideIcons.chevronRight, color: lv.textSecondary),
              onTap: () => context.push(Routes.gallery),
            ),
          ]),
        section(t.meAbout, [
          Padding(
            padding: const EdgeInsets.all(LvSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LvSpace.s3,
              children: [
                const BrandMark(),
                // Scope note — must appear on the About screen (spec §1.3).
                Text(
                  t.meScopeNote,
                  style: LvType.bodyS.copyWith(color: lv.textSecondary),
                ),
                Text(
                  t.meVersion('0.1.0', config.flavor.name),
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
