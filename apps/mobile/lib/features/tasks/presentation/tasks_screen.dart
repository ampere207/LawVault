import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/format.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/copilot/presentation/copilot_sheet.dart';
import 'package:lawvault_mobile/features/tasks/data/my_tasks.dart';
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

/// Field tasks assigned to the officer (kept on the phone for offline use, P3.2) and custody transfers waiting
/// for them. Results come from the server after it answers (no optimistic updates).
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ScreenHeader(eyebrow: 'Field', title: 'Tasks'),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref
                ..invalidate(myTasksProvider)
                ..invalidate(custodyInboxProvider);
              await ref.read(myTasksProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.all(LvSpace.s6),
              children: const [
                _SectionTitle('Assigned to you'),
                _AssignedTasks(),
                SizedBox(height: LvSpace.s8),
                _SectionTitle('Custody transfers'),
                _Transfers(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: LvSpace.s3),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: LvType.heading.copyWith(color: context.lv.textPrimary),
      ),
    ),
  );
}

class _AssignedTasks extends ConsumerWidget {
  const _AssignedTasks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lv = context.lv;
    return ref
        .watch(myTasksProvider)
        .when(
          loading: () => const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading tasks'),
          ),
          error: (e, _) => EmptyState(
            icon: LucideIcons.triangleAlert,
            title: 'Tasks could not be loaded',
            body: CaptureFailure.from(e).message,
            action: OutlinedButton(
              onPressed: () => ref.invalidate(myTasksProvider),
              child: const Text('Retry'),
            ),
          ),
          data: (my) {
            final now = DateTime.now();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LvSpace.s3,
              children: [
                if (my.offline)
                  Text(
                    my.fetchedAt == null
                        ? 'Offline, and no saved copy on this phone yet.'
                        : 'Offline: showing the copy saved '
                              '${formatInstant(my.fetchedAt!)}.',
                    style: LvType.caption.copyWith(color: lv.statePending),
                  ),
                if (my.tasks.isEmpty)
                  const EmptyState(
                    icon: LucideIcons.clipboardList,
                    title: 'No tasks assigned',
                    body:
                        'Tasks an investigator assigns to you appear here '
                        'and stay available offline.',
                  )
                else
                  for (final t in my.tasks)
                    _TaskCard(task: t, overdue: isOverdue(t, now)),
              ],
            );
          },
        );
  }
}

class _TaskCard extends ConsumerStatefulWidget {
  const _TaskCard({required this.task, required this.overdue});
  final Task task;
  final bool overdue;

  @override
  ConsumerState<_TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends ConsumerState<_TaskCard> {
  bool _busy = false;
  String? _error;

  Future<void> _complete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(apiProvider)
          .getTasksApi()
          .completeTask(
            id: widget.task.id,
            completeTaskRequest: CompleteTaskRequest(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Marked done. Captures that named this task are linked.',
          ),
        ),
      );
      ref.invalidate(myTasksProvider);
    } on Object catch (e) {
      if (mounted) setState(() => _error = CaptureFailure.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The copilot is for investigators and supervisors (spec §3 copilot.query); the API enforces it.
  bool get _canAsk {
    final auth = ref.watch(authControllerProvider);
    return auth.hasRole(Role.INVESTIGATOR) || auth.hasRole(Role.SUPERVISOR);
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final t = widget.task;
    final open = t.status == TaskStatus.OPEN;
    final state = widget.overdue ? 'Overdue' : t.status.name.toLowerCase();
    return Container(
      padding: const EdgeInsets.all(LvSpace.s4),
      decoration: BoxDecoration(
        color: lv.bgRaised,
        borderRadius: BorderRadius.circular(LvRadius.rCard),
        border: Border.all(
          color: widget.overdue ? lv.stateMismatch : lv.lineSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LvSpace.s2,
        children: [
          Text(t.title, style: LvType.heading.copyWith(color: lv.textPrimary)),
          Text(
            '${t.caseCode} · $state'
            '${t.dueAt != null ? ' · due ${formatInstant(t.dueAt!)}' : ''}',
            style: LvType.caption.copyWith(
              color: widget.overdue ? lv.stateMismatch : lv.textSecondary,
            ),
          ),
          Text(
            '${t.lat.toStringAsFixed(5)}, ${t.lon.toStringAsFixed(5)} · '
            'within ${t.radiusM} m',
            style: LvType.mono.copyWith(color: lv.textSecondary),
          ),
          if (t.instructions != null)
            Text(
              t.instructions!,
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
          if (_canAsk)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => showCopilotSheet(
                  context,
                  caseId: t.caseId,
                  caseCode: t.caseCode,
                ),
                icon: const Icon(LucideIcons.sparkles),
                label: const Text('Ask copilot about this case'),
              ),
            ),
          if (open && t.can.complete)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: _busy ? null : _complete,
                child: Text(_busy ? 'Saving…' : 'Mark done'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Transfers extends ConsumerWidget {
  const _Transfers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(custodyInboxProvider)
        .when(
          loading: () => const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Loading transfers',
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
                  ? 'No access to custody transfers'
                  : 'Transfers could not be loaded',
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
              return const EmptyState(
                icon: LucideIcons.packageCheck,
                title: 'Nothing waiting for you',
                body: 'Custody transfers sent to you appear here.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LvSpace.s3,
              children: [for (final w in waiting) _TransferCard(item: w)],
            );
          },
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
