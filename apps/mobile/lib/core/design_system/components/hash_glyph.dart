import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:lawvault_mobile/core/design_system/components/hatched.dart';
import 'package:lawvault_mobile/core/design_system/hash_glyph_logic.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

enum HashGlyphSize {
  sm(cell: 6, gap: 1, pad: LvSpace.s1),
  md(cell: 10, gap: 2, pad: 6),
  lg(cell: 16, gap: LvSpace.s1, pad: LvSpace.s2);

  const HashGlyphSize({
    required this.cell,
    required this.gap,
    required this.pad,
  });
  final double cell;
  final double gap;
  final double pad;
}

/// Deterministic visual fingerprint of a SHA-256 (docs/design-system.md#hashglyph).
class HashGlyph extends StatefulWidget {
  const HashGlyph({
    required this.sha256,
    this.size = HashGlyphSize.md,
    this.showHex = true,
    this.compareWith,
    this.copyable = true,
    super.key,
  });

  final String? sha256;
  final HashGlyphSize size;
  final bool showHex;
  final String? compareWith;
  final bool copyable;

  @override
  State<HashGlyph> createState() => _HashGlyphState();
}

class _HashGlyphState extends State<HashGlyph> {
  bool _copied = false;

  Color _tone(GlyphTone t, BuildContext context) => switch (t) {
    GlyphTone.brass => context.lv.brandBrass,
    GlyphTone.fsl => context.lv.orgFsl,
    GlyphTone.police => context.lv.orgPolice,
    GlyphTone.court => context.lv.orgCourt,
  };

  Future<void> _copy(String hash) async {
    await Clipboard.setData(ClipboardData(text: hash));
    if (!mounted) return;
    setState(() => _copied = true);
    await SemanticsService.sendAnnouncement(
      View.of(context),
      'Hash copied',
      TextDirection.ltr,
    );
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final s = widget.size;
    final textStyle = (s == HashGlyphSize.sm ? LvType.caption : LvType.mono)
        .copyWith(fontFamily: LvFonts.mono, color: lv.textSecondary);

    if (!isSha256(widget.sha256)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(LvRadius.rInput),
        child: Hatched(
          color: lv.lineStrong,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: LvSpace.s2,
              vertical: LvSpace.s1,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: lv.lineStrong),
              borderRadius: BorderRadius.circular(LvRadius.rInput),
            ),
            child: Text('hash — missing', style: textStyle),
          ),
        ),
      );
    }

    final hash = widget.sha256!.toLowerCase();
    final cells = glyphCells(hash);
    final diff = isSha256(widget.compareWith)
        ? diffCells(hash, widget.compareWith!)
        : null;
    final diffCount = diff?.where((d) => d).length ?? 0;

    final grid = SizedBox(
      width: glyphCols * s.cell + (glyphCols - 1) * s.gap,
      height: glyphRows * s.cell + (glyphRows - 1) * s.gap,
      child: Wrap(
        spacing: s.gap,
        runSpacing: s.gap,
        children: [
          for (final c in cells)
            Container(
              width: s.cell,
              height: s.cell,
              decoration: BoxDecoration(
                color: _tone(c.tone, context).withValues(
                  alpha: diff != null && !diff[c.index] ? 0.25 : c.intensity,
                ),
                borderRadius: BorderRadius.circular(1.5),
                border: diff != null && diff[c.index]
                    ? Border.all(color: lv.stateMismatch)
                    : null,
              ),
            ),
        ],
      ),
    );

    // Ink (not Container) so the copy ripple paints above the sunken fill.
    final body = Ink(
      padding: EdgeInsets.all(s.pad),
      decoration: BoxDecoration(
        color: lv.bgSunken,
        border: Border.all(color: lv.lineSubtle),
        borderRadius: BorderRadius.circular(LvRadius.rInput),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          grid,
          if (widget.showHex) ...[
            const SizedBox(width: LvSpace.s2),
            Text(_copied ? 'copied ✓' : shortHash(hash), style: textStyle),
          ],
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: widget.copyable,
          label:
              'SHA-256 fingerprint ${shortHash(hash)}${widget.copyable ? ', copy full hash' : ''}',
          excludeSemantics: true,
          child: widget.copyable
              ? InkWell(
                  borderRadius: BorderRadius.circular(LvRadius.rInput),
                  onTap: () => _copy(hash),
                  child: body,
                )
              : body,
        ),
        if (diff != null) ...[
          const SizedBox(height: LvSpace.s1),
          Text(
            '$diffCount of $glyphCellCount cells differ',
            style: LvType.caption.copyWith(color: lv.textSecondary),
          ),
        ],
      ],
    );
  }
}
