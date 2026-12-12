import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/components/hash_glyph.dart';
import 'package:lawvault_mobile/core/design_system/format.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/failure_text.dart';
import 'package:lawvault_mobile/core/l10n.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/queue/application/queue_providers.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

String _stateLabel(AppLocalizations t, QueueState s) => switch (s) {
  QueueState.queued => t.queueStateQueued,
  QueueState.uploading => t.queueStateUploading,
  QueueState.sealing => t.queueStateSealing,
  QueueState.registering => t.queueStateRegistering,
  QueueState.registered => t.queueStateRegistered,
  QueueState.retrying => t.queueStateRetrying,
  QueueState.failed => t.queueStateFailed,
};

/// Sync queue (spec §12.3, §19.6): every capture with its state, kept across app restarts. Items leave the
/// phone only after the server confirms registration.
class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    final t = context.l10n;
    final items = ref.watch(queueItemsProvider);
    final sync = ref.watch(syncControllerProvider);
    final pending =
        items.value?.where((c) => c.state != QueueState.registered).length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(eyebrow: t.queueEyebrow, title: t.queueTitle),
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
                      if (!sync.online) t.queueOffline,
                      if (sync.syncing)
                        t.queueSyncing
                      else
                        t.queueWaiting(pending),
                      if (sync.lastSync != null)
                        t.queueLastSync(
                          formatInstant(sync.lastSync!, compact: true),
                        ),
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
                label: Text(t.queueSyncNow),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.when(
            loading: () => Center(
              child: CircularProgressIndicator(semanticsLabel: t.queueOpening),
            ),
            error: (_, _) => EmptyState(
              icon: LucideIcons.lock,
              title: t.queueLockedTitle,
              body: t.queueLockedBody,
            ),
            data: (list) => list.isEmpty
                ? EmptyState(
                    icon: LucideIcons.inbox,
                    title: t.queueEmptyTitle,
                    body: t.queueEmptyBody,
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
    final t = context.l10n;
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
              if (item.signatureB64 != null) t.queueSigned else t.queueUnsigned,
            ].join(' · '),
            style: LvType.caption.copyWith(color: lv.textSecondary),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              _stateLabel(t, item.state),
              style: LvType.bodyS.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (item.state == QueueState.uploading)
            LinearProgressIndicator(
              value: fraction,
              semanticsLabel: t.queueUploadProgress,
            ),
          HashGlyph(sha256: item.sha256, size: HashGlyphSize.sm),
          if (item.lastError != null && item.state != QueueState.registered)
            Text(
              failureText(t, item.lastErrorCode, item.lastError!),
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
                child: Text(t.queueRetryNow),
              ),
            ),
        ],
      ),
    );
  }
}
