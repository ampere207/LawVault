import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/components/hash_glyph.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/capture/application/upload_queue.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const Map<CaptureStage, String> _stageLabel = {
  CaptureStage.waiting: 'Waiting',
  CaptureStage.hashing: 'Fingerprinting on this phone',
  CaptureStage.sending: 'Uploading',
  CaptureStage.sealing: 'Server checking, encrypting and storing',
  CaptureStage.registering: 'Registering on the ledger',
  CaptureStage.registered: 'Registered on the ledger',
  CaptureStage.failed: 'Not registered',
};

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(uploadQueueProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(eyebrow: 'Sync', title: 'Queue'),
        Expanded(
          child: items.isEmpty
              ? const EmptyState(
                  icon: LucideIcons.inbox,
                  title: 'Nothing waiting',
                  body:
                      'Captures appear here while they are fingerprinted, '
                      'uploaded and registered. The encrypted offline queue '
                      'arrives in P2.2.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(LvSpace.s6),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: LvSpace.s3),
                  itemBuilder: (_, i) => _ItemCard(item: items[i]),
                ),
        ),
      ],
    );
  }
}

class _ItemCard extends ConsumerWidget {
  const _ItemCard({required this.item});
  final CaptureItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    final queue = ref.read(uploadQueueProvider.notifier);
    final color = switch (item.stage) {
      CaptureStage.registered => lv.stateVerified,
      CaptureStage.failed => lv.stateMismatch,
      _ => lv.statePending,
    };
    final showBar =
        item.stage == CaptureStage.hashing ||
        item.stage == CaptureStage.sending;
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
            item.title,
            style: LvType.heading.copyWith(color: lv.textPrimary),
          ),
          Text(
            [item.caseCode, ?item.evidenceCode].join(' · '),
            style: LvType.caption.copyWith(color: lv.textSecondary),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              _stageLabel[item.stage]!,
              style: LvType.bodyS.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (showBar)
            LinearProgressIndicator(
              value: item.fraction,
              semanticsLabel: _stageLabel[item.stage],
            ),
          if (item.sha256 != null)
            HashGlyph(sha256: item.sha256, size: HashGlyphSize.sm),
          if (item.failure != null) ...[
            Text(
              item.failure!.message,
              style: LvType.bodyS.copyWith(color: lv.textPrimary),
            ),
            Row(
              spacing: LvSpace.s2,
              children: [
                FilledButton(
                  onPressed: () => queue.retry(item.id),
                  child: const Text('Retry'),
                ),
                TextButton(
                  onPressed: () => queue.dismiss(item.id),
                  child: const Text('Remove from list'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
