import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/failure_text.dart';
import 'package:lawvault_mobile/core/l10n.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Splits a server excerpt into plain and matched parts (matched words are wrapped in ⟦ ⟧).
List<({String text, bool match})> excerptParts(String excerpt) {
  final out = <({String text, bool match})>[];
  final re = RegExp('⟦([^⟧]*)⟧');
  var at = 0;
  for (final m in re.allMatches(excerpt)) {
    if (m.start > at) {
      out.add((text: excerpt.substring(at, m.start), match: false));
    }
    out.add((text: m.group(1) ?? '', match: true));
    at = m.end;
  }
  if (at < excerpt.length) out.add((text: excerpt.substring(at), match: false));
  return out;
}

final FutureProviderFamily<LegalSearchResult, String> legalSearchProvider =
    FutureProvider.autoDispose.family<LegalSearchResult, String>((
      ref,
      q,
    ) async {
      try {
        final r = await ref
            .watch(apiProvider)
            .getLegalApi()
            .searchLegal(q: q, limit: 15);
        return r.data!;
      } on Object catch (e) {
        throw CaptureFailure.from(e);
      }
    });

/// Quick reference (spec §19.5): search the stored BNS/BNSS/BSA text. Full reading and suggestions are on the web.
class LegalScreen extends ConsumerStatefulWidget {
  const LegalScreen({super.key});

  @override
  ConsumerState<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends ConsumerState<LegalScreen> {
  final _c = TextEditingController();
  Timer? _debounce;
  String _q = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.meLegal)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(LvSpace.s4),
            child: TextField(
              controller: _c,
              decoration: InputDecoration(
                prefixIcon: const Icon(LucideIcons.search),
                labelText: l.legalSearchLabel,
              ),
              onChanged: (v) {
                _debounce?.cancel();
                _debounce = Timer(
                  const Duration(milliseconds: 350),
                  () => setState(() => _q = v.trim()),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: LvSpace.s4),
            child: Text(
              // The stored Acts are English; say so rather than imply a translation.
              l.localeName == 'en'
                  ? l.legalQuoteNote
                  : '${l.legalQuoteNote} ${l.legalEnglishText}',
              style: LvType.caption.copyWith(color: lv.textSecondary),
            ),
          ),
          Expanded(child: _results()),
        ],
      ),
    );
  }

  Widget _results() {
    final l = context.l10n;
    if (_q.length < 2) {
      return EmptyState(
        icon: LucideIcons.scale,
        title: l.legalEmptyTitle,
        body: l.legalEmptyBody,
      );
    }
    final lv = context.lv;
    return ref
        .watch(legalSearchProvider(_q))
        .when(
          loading: () => Center(
            child: CircularProgressIndicator(semanticsLabel: l.legalSearching),
          ),
          error: (e, _) {
            final f = CaptureFailure.from(e);
            return EmptyState(
              icon: f.code == 'OFFLINE'
                  ? LucideIcons.wifiOff
                  : LucideIcons.triangleAlert,
              title: f.code == 'OFFLINE' ? l.offlineTitle : l.legalFailed,
              body: f.code == 'OFFLINE'
                  ? l.legalOfflineBody
                  : failureText(l, f.code, f.message),
            );
          },
          data: (r) {
            if (r.items.isEmpty) {
              return EmptyState(
                icon: LucideIcons.searchX,
                title: r.corpusEmpty ? l.legalNoCorpus : l.legalNoMatch,
                body: r.corpusEmpty ? l.legalNoCorpusBody : l.legalNoMatchBody,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(LvSpace.s4),
              itemCount: r.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: LvSpace.s3),
              itemBuilder: (_, i) {
                final h = r.items[i];
                return Container(
                  padding: const EdgeInsets.all(LvSpace.s4),
                  decoration: BoxDecoration(
                    color: lv.bgRaised,
                    borderRadius: BorderRadius.circular(LvRadius.rCard),
                    border: Border.all(color: lv.lineSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: LvSpace.s2,
                    children: [
                      Text(
                        h.citation,
                        style: LvType.mono.copyWith(color: lv.brandBrass),
                      ),
                      Text(
                        h.title,
                        style: LvType.heading.copyWith(color: lv.textPrimary),
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            for (final p in excerptParts(h.excerpt))
                              TextSpan(
                                text: p.text,
                                style: p.match
                                    ? TextStyle(
                                        fontWeight: FontWeight.w700,
                                        backgroundColor: lv.brandBrass
                                            .withValues(alpha: 0.2),
                                      )
                                    : null,
                              ),
                          ],
                        ),
                        style: LvType.bodyS.copyWith(color: lv.textPrimary),
                      ),
                      Text(
                        l.legalSource(
                          h.source_.sourceKey,
                          h.source_.versionNote,
                        ),
                        style: LvType.caption.copyWith(color: lv.textSecondary),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
  }
}
