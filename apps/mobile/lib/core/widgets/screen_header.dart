import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Eyebrow + Fraunces title used at the top of each tab.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    required this.eyebrow,
    required this.title,
    this.trailing,
    super.key,
  });

  final String eyebrow;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        LvSpace.s6,
        LvSpace.s4,
        LvSpace.s6,
        LvSpace.s2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: LvSpace.s1,
              children: [
                Text(
                  eyebrow.toUpperCase(),
                  style: LvType.caption.copyWith(
                    color: lv.brandBrass,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  title,
                  style: LvType.displayL.copyWith(color: lv.textPrimary),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
