import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/components/hash_glyph.dart';
import 'package:lawvault_mobile/core/design_system/format.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/queue/application/queue_providers.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const Map<QueueState, String> _stateLabel = {
  QueueState.queued: 'Sealed on this phone · waiting for a network',
  QueueState.uploading: 'Uploading',
  QueueState.sealing: 'Server checking, encrypting and storing',
  QueueState.registering: 'Registering on the ledger',
  QueueState.registered: 'Registered on the ledger',
  QueueState.retrying: 'Will retry automatically',
  QueueState.failed: 'Not registered · needs your attention',
};

/// Sync queue (spec §12.3, §19.6): every capture with its state, kept across app restarts. Items leave the
/// phone only after the server confirms registration.
class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    final items = ref.watch(queueItemsProvider);
    final sync = ref.watch(syncControllerProvider);
    final pending =
        items.value?.where((c) => c.state != QueueState.registered).length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(eyebrow: 'Sync', title: 'Queue'),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            LvSpace.s6,
            0,
            LvSpace.s6,
            LvSpace.s3,
          ),
          child: Row(
            spacing: LvSpace.s3,
            children: [
              Icon(
                sync.online ? LucideIcons.wifi : LucideIcons.wifiOff,
                size: 18,
                color: sync.online ? lv.stateVerified : lv.statePending,
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    [
                      if (!sync.online) 'Offline',
                      if (sync.syncing) 'Syncing…' else '$pending waiting',
                      if (sync.lastSync != null)
                        'last sync ${formatInstant(sync.lastSync!, compact: true)}',
                    ].join(' · '),
                    style: LvType.bodyS.copyWith(color: lv.textSecondary),
                  ),
                ),
              ),
              OutlinedButton.icon(
                key: const ValueKey('sync-now'),
                onPressed: sync.syncing
                    ? null
                    : () => ref.read(syncControllerProvider.notifier).syncNow(),
                icon: const Icon(LucideIcons.refreshCw, size: 16),
                label: const Text('Sync now'),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.when(
            loading: () => const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Opening the queue',
              ),
            ),
            error: (_, _) => const EmptyState(
              icon: LucideIcons.lock,
              title: 'Queue could not be opened',
              body:
                  'The encrypted queue on this phone could not be unlocked. Restart the app; if this persists, '
                  'tell your administrator before reinstalling (captures not yet registered are stored in it).',
            ),
            data: (list) => list.isEmpty
                ? const EmptyState(
                    icon: LucideIcons.inbox,
                    title: 'Nothing waiting',
                    body:
                        'Captures appear here, encrypted on this phone, until the server confirms they are '
                        'registered. They are kept if the app closes or the phone restarts.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      LvSpace.s6,
                      0,
                      LvSpace.s6,
                      LvSpace.s6,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: LvSpace.s3),
                    itemBuilder: (_, i) => _ItemCard(item: list[i]),
                  ),
          ),
        ),
      ],
    );
  }
}

class _ItemCard extends ConsumerWidget {
  const _ItemCard({required this.item});
  final Capture item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    final color = switch (item.state) {
      QueueState.registered => lv.stateVerified,
      QueueState.failed => lv.stateMismatch,
      _ => lv.statePending,
    };
    final fraction =
        ref.watch(uploadProgressProvider).value?[item.captureId] ??
        (item.sizeBytes == 0 ? 1.0 : item.offset / item.sizeBytes);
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
            [
              item.caseCode,
              ?item.evidenceCode,
              if (item.signatureB64 != null)
                'signed on this phone'
              else
                'unsigned',
            ].join(' · '),
            style: LvType.caption.copyWith(color: lv.textSecondary),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              _stateLabel[item.state]!,
              style: LvType.bodyS.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (item.state == QueueState.uploading)
            LinearProgressIndicator(
              value: fraction,
              semanticsLabel: 'Upload progress',
            ),
          HashGlyph(sha256: item.sha256, size: HashGlyphSize.sm),
          if (item.lastError != null && item.state != QueueState.registered)
            Text(
              item.lastError!,
              style: LvType.bodyS.copyWith(color: lv.textPrimary),
            ),
          if (item.state == QueueState.failed ||
              item.state == QueueState.retrying)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: () => ref
                    .read(syncControllerProvider.notifier)
                    .retry(item.captureId),
                child: const Text('Retry now'),
              ),
            ),
        ],
      ),
    );
  }
}
