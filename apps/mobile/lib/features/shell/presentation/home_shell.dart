import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/l10n.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom navigation: Tasks · Map · Capture (centre) · Queue · Me (spec §19.5).
class HomeShell extends StatelessWidget {
  const HomeShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  static const captureIndex = 2;

  void _go(int i) =>
      shell.goBranch(i, initialLocation: i == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final t = context.l10n;
    return Scaffold(
      body: SafeArea(bottom: false, child: shell),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: lv.bgRaised,
          border: Border(top: BorderSide(color: lv.lineSubtle)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Row(
              children: [
                _NavItem(
                  id: 'tasks',
                  icon: LucideIcons.listTodo,
                  label: t.navTasks,
                  selected: shell.currentIndex == 0,
                  onTap: () => _go(0),
                ),
                _NavItem(
                  id: 'map',
                  icon: LucideIcons.map,
                  label: t.navMap,
                  selected: shell.currentIndex == 1,
                  onTap: () => _go(1),
                ),
                Expanded(
                  child: Center(
                    child: _CaptureButton(
                      selected: shell.currentIndex == captureIndex,
                      onTap: () => _go(captureIndex),
                    ),
                  ),
                ),
                _NavItem(
                  id: 'queue',
                  icon: LucideIcons.inbox,
                  label: t.navQueue,
                  selected: shell.currentIndex == 3,
                  onTap: () => _go(3),
                ),
                _NavItem(
                  id: 'me',
                  icon: LucideIcons.circleUser,
                  label: t.navMe,
                  selected: shell.currentIndex == 4,
                  onTap: () => _go(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.id,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  /// Stable key suffix (labels are translated).
  final String id;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Expanded(
      key: ValueKey('nav-$id'),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 36,
          child: SizedBox(
            height: LvSize.touchMin + 16,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: LvSpace.s1,
              children: [
                AnimatedContainer(
                  duration: LvMotion.standard,
                  curve: LvMotion.easeOut,
                  width: selected ? 20 : 0,
                  height: 2,
                  decoration: BoxDecoration(
                    color: lv.brandBrass,
                    borderRadius: BorderRadius.circular(LvRadius.rFull),
                  ),
                ),
                Icon(
                  icon,
                  size: 22,
                  color: selected ? lv.brandBrass : lv.textSecondary,
                ),
                Text(
                  label,
                  style: LvType.caption.copyWith(
                    color: selected ? lv.textPrimary : lv.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Prominent brass Capture button in the centre of the bar (spec §19.5).
class _CaptureButton extends StatelessWidget {
  const _CaptureButton({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Semantics(
      key: const ValueKey('nav-capture'),
      button: true,
      selected: selected,
      label: context.l10n.navCapture,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () {
          unawaited(HapticFeedback.mediumImpact());
          onTap();
        },
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: lv.brandBrass,
            border: Border.all(color: lv.bgBase, width: 4),
            boxShadow: [
              BoxShadow(
                color: lv.brandBrass.withValues(alpha: selected ? 0.45 : 0.25),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Icon(LucideIcons.aperture, size: 26, color: lv.onBrass),
        ),
      ),
    );
  }
}
