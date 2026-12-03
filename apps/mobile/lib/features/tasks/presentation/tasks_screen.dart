import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

final FutureProvider<CustodyInbox> custodyInboxProvider =
    FutureProvider.autoDispose<CustodyInbox>((ref) async {
      try {
        final r = await ref
            .watch(apiProvider)
            .getCustodyApi()
            .getCustodyInbox();
        return r.data!;
      } on Object catch (e) {
        throw CaptureFailure.from(e);
      }
    });

const Map<OrgCode, String> _org = {
  OrgCode.POLICE: 'Police',
  OrgCode.FSL: 'FSL',
  OrgCode.COURT: 'Court',
};

/// Field tasks (P3.2) are not here yet; this lists custody transfers waiting for the user, who can accept or
/// reject them on the phone. Results come from the server after the ledger answers (no optimistic updates).
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inbox = ref.watch(custodyInboxProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(eyebrow: 'Field', title: 'Tasks'),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(custodyInboxProvider.future),
            child: inbox.when(
              loading: () => const Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Loading tasks',
                ),
              ),
              error: (e, _) {
                final f = CaptureFailure.from(e);
                final offline = f.code == 'OFFLINE';
                final denied = f.code == 'FORBIDDEN' || f.code == 'HTTP_403';
                return EmptyState(
                  icon: offline
                      ? LucideIcons.wifiOff
                      : denied
                      ? LucideIcons.lock
                      : LucideIcons.triangleAlert,
                  title: offline
                      ? 'You’re offline'
                      : denied
                      ? 'No access to custody tasks'
                      : 'Tasks could not be loaded',
                  body: offline
                      ? 'Reconnect to see transfers waiting for you.'
                      : f.message,
                  action: denied
                      ? null
                      : OutlinedButton(
                          onPressed: () => ref.invalidate(custodyInboxProvider),
                          child: const Text('Retry'),
                        ),
                );
              },
              data: (inbox) {
                final waiting = inbox.incoming
                    .where((i) => i.pending != null)
                    .toList();
                if (waiting.isEmpty) {
                  return ListView(
                    children: const [
                      SizedBox(height: LvSpace.s8),
                      EmptyState(
                        icon: LucideIcons.clipboardList,
                        title: 'Nothing waiting for you',
                        body:
                            'Custody transfers sent to you appear here. '
                            'Field task assignment arrives in P3.2.',
                      ),
                    ],
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(LvSpace.s6),
                  itemCount: waiting.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: LvSpace.s3),
                  itemBuilder: (_, i) => _TransferCard(item: waiting[i]),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _TransferCard extends ConsumerStatefulWidget {
  const _TransferCard({required this.item});
  final CustodyInboxItem item;

  @override
  ConsumerState<_TransferCard> createState() => _TransferCardState();
}

class _TransferCardState extends ConsumerState<_TransferCard> {
  bool _busy = false;
  String? _error;

  Future<void> _respond({String? rejectReason}) async {
    final ev = widget.item.evidence;
    final seq = widget.item.pending!.seq;
    final api = ref.read(apiProvider).getCustodyApi();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = rejectReason == null
          ? await api.acceptTransfer(
              id: ev.id,
              seq: seq,
              respondTransferRequest: RespondTransferRequest(),
            )
          : await api.rejectTransfer(
              id: ev.id,
              seq: seq,
              rejectTransferRequest: RejectTransferRequest(
                reason: rejectReason,
              ),
            );
      if (!mounted) return;
      final queued = r.data?.outcome == CustodyResultOutcomeEnum.QUEUED;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            queued
                ? 'Sent. The ledger is busy, so it takes effect once it '
                      'is recorded.'
                : rejectReason == null
                ? 'Accepted and recorded on the ledger.'
                : 'Rejected and recorded on the ledger.',
          ),
        ),
      );
      ref.invalidate(custodyInboxProvider);
    } on Object catch (e) {
      if (mounted) setState(() => _error = CaptureFailure.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _ReasonDialog(),
    );
    if (reason != null) await _respond(rejectReason: reason);
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final it = widget.item;
    final p = it.pending!;
    final isTransfer = p.kind == CustodyInboxItemPendingKindEnum.TRANSFER;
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
            it.evidence.title,
            style: LvType.heading.copyWith(color: lv.textPrimary),
          ),
          Text(
            '${it.evidence.code} · ${it.caseCode}',
            style: LvType.caption.copyWith(color: lv.textSecondary),
          ),
          Text(
            isTransfer
                ? 'Transfer from ${_org[p.fromOrg] ?? 'another organisation'}'
                : 'Court submission to acknowledge',
            style: LvType.bodyS.copyWith(color: lv.textPrimary),
          ),
          if (_error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: LvType.bodyS.copyWith(color: lv.stateMismatch),
              ),
            ),
          if (isTransfer)
            Row(
              spacing: LvSpace.s2,
              children: [
                FilledButton(
                  onPressed: _busy ? null : _respond,
                  child: Text(_busy ? 'Recording on ledger…' : 'Accept'),
                ),
                OutlinedButton(
                  onPressed: _busy ? null : _reject,
                  child: const Text('Reject'),
                ),
              ],
            )
          else
            Text(
              'Acknowledge court receipt in the web workspace.',
              style: LvType.caption.copyWith(color: lv.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog();

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _c = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Reject this transfer'),
    content: TextField(
      controller: _c,
      autofocus: true,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: 'Reason (recorded on the ledger)',
        errorText: _error,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Back'),
      ),
      FilledButton(
        onPressed: () {
          final r = _c.text.trim();
          if (r.length < 3) {
            setState(() => _error = 'Give a reason of at least 3 characters.');
            return;
          }
          Navigator.pop(context, r);
        },
        child: const Text('Reject transfer'),
      ),
    ],
  );
}
