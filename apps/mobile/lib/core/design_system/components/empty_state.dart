import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Fraunces headline + line illustration + one clear action (spec §19.3).
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LvSpace.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: LvSpace.s4,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: lv.bgRaised,
                border: Border.all(color: lv.lineStrong),
              ),
              child: Icon(icon, size: 36, color: lv.brandBrass),
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: LvType.title.copyWith(color: lv.textPrimary),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                body,
                textAlign: TextAlign.center,
                style: LvType.body.copyWith(color: lv.textSecondary),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}
