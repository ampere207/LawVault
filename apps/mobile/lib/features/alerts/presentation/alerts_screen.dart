import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/features/alerts/data/alerts_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Open alerts for supervisors (spec §11.7, §19.5: alerts on mobile). Acknowledge here after a confirmation;
/// insider-threat flags show the model's reasons and are reviewed on the web by a supervisor other than the
/// person flagged. Nothing here says anyone did anything wrong.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(openAlertsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(openAlertsProvider.future),
        child: alerts.when(
          loading: () => const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading alerts'),
          ),
          error: (e, _) {
            final f = CaptureFailure.from(e);
            final (icon, title, body) = switch (f.code) {
              'OFFLINE' => (
                LucideIcons.wifiOff,
                'You’re offline',
                'Alerts need a connection. Pull down to try again.',
              ),
              'FORBIDDEN' => (
                LucideIcons.shieldOff,
                'Alerts go to supervisors',
                'Supervisors and system administrators receive these alerts.',
              ),
              _ => (
                LucideIcons.triangleAlert,
                'Alerts could not load',
                f.message,
              ),
            };
            return ListView(
              children: [EmptyState(icon: icon, title: title, body: body)],
            );
          },
          data: (list) => list.items.isEmpty
              ? ListView(
                  children: const [
                    EmptyState(
                      icon: LucideIcons.bellOff,
                      title: 'No open alerts',
                      body:
                          'Integrity failures, storage problems and unusual '
                          'access patterns appear here.',
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(LvSpace.s4),
                  itemCount: list.items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: LvSpace.s3),
                  itemBuilder: (_, i) => AlertTile(alert: list.items[i]),
                ),
        ),
      ),
    );
  }
}

class AlertTile extends ConsumerStatefulWidget {
  const AlertTile({required this.alert, super.key});
  final Alert alert;

  @override
  ConsumerState<AlertTile> createState() => _AlertTileState();
}

class _AlertTileState extends ConsumerState<AlertTile> {
  bool _saving = false;

  Color _severityColor(LvColors lv) => switch (widget.alert.severity) {
    AlertSeverity.CRITICAL || AlertSeverity.HIGH => lv.stateMismatch,
    AlertSeverity.WARN => lv.statePending,
    AlertSeverity.INFO => lv.lineStrong,
  };

  Future<void> _ack() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Acknowledge this alert?'),
        content: Text(
          widget.alert.anomaly != null
              ? 'This records that you have seen it. It does not review the '
                    'access flag; that is done on the web.'
              : 'This records that you have seen it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Acknowledge'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(alertsRepositoryProvider).acknowledge(widget.alert.id);
      // No optimistic update: the list reloads from the server.
      ref.invalidate(openAlertsProvider);
    } on Object catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(CaptureFailure.from(e).message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final a = widget.alert;
    final reasons = insiderReasons(a);
    final sev = _severityColor(lv);
    return Semantics(
      container: true,
      label: '${alertSeverityLabel(a.severity)}: ${alertKindLabel(a.kind)}',
      child: Container(
        padding: const EdgeInsets.all(LvSpace.s4),
        decoration: BoxDecoration(
          color: lv.bgRaised,
          borderRadius: BorderRadius.circular(LvRadius.rCard),
          border: Border.all(
            color: a.severity == AlertSeverity.CRITICAL ? sev : lv.lineSubtle,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LvSpace.s2,
          children: [
            Row(
              spacing: LvSpace.s2,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: LvSpace.s2,
                    vertical: LvSpace.s1,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(LvRadius.rFull),
                    border: Border.all(color: sev),
                  ),
                  child: Text(
                    alertSeverityLabel(a.severity).toUpperCase(),
                    style: LvType.caption.copyWith(color: lv.textPrimary),
                  ),
                ),
                Expanded(
                  child: Text(
                    alertKindLabel(a.kind),
                    style: LvType.heading.copyWith(color: lv.textPrimary),
                  ),
                ),
              ],
            ),
            Text(
              a.message,
              style: LvType.bodyS.copyWith(color: lv.textPrimary),
            ),
            if (a.evidenceCode != null)
              Text(
                a.evidenceCode!,
                style: LvType.mono.copyWith(color: lv.brandBrass),
              ),
            if (reasons.isNotEmpty) ...[
              Text(
                'Flagged for review — why this day stood out',
                style: LvType.caption.copyWith(color: lv.truthSuggested),
              ),
              for (final r in reasons)
                Text(
                  '${r.label}: ${r.value} (typical up to ${r.typical})',
                  style: LvType.bodyS.copyWith(color: lv.textSecondary),
                ),
              Text(
                'Review on the web. ${a.anomaly?.limitations ?? ''}',
                style: LvType.caption.copyWith(color: lv.textTertiary),
              ),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: _saving ? null : _ack,
                child: Text(_saving ? 'Saving…' : 'Acknowledge'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
