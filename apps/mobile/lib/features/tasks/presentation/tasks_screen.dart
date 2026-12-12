import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/format.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/failure_text.dart';
import 'package:lawvault_mobile/core/l10n.dart';
import 'package:lawvault_mobile/core/widgets/screen_header.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/copilot/presentation/copilot_sheet.dart';
import 'package:lawvault_mobile/features/queue/application/queue_providers.dart';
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

String _org(AppLocalizations t, OrgCode? o) => switch (o) {
  OrgCode.POLICE => t.orgPolice,
  OrgCode.FSL => t.orgFsl,
  OrgCode.COURT => t.orgCourt,
  _ => t.orgOther,
};

String _failure(BuildContext context, Object e) {
  final f = CaptureFailure.from(e);
  return failureText(context.l10n, f.code, f.message);
}

/// Field tasks assigned to the officer (kept on the phone for offline use, P3.2) and custody transfers waiting
/// for them. Results come from the server after it answers (no optimistic updates).
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(eyebrow: t.fieldEyebrow, title: t.navTasks),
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
              children: [
                _SectionTitle(t.tasksAssigned),
                const _AssignedTasks(),
                const SizedBox(height: LvSpace.s8),
                _SectionTitle(t.tasksTransfers),
                const _Transfers(),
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
    final l = context.l10n;
    return ref
        .watch(myTasksProvider)
        .when(
          loading: () => Center(
            child: CircularProgressIndicator(semanticsLabel: l.tasksLoading),
          ),
          error: (e, _) => EmptyState(
            icon: LucideIcons.triangleAlert,
            title: l.tasksLoadFailed,
            body: _failure(context, e),
            action: OutlinedButton(
              onPressed: () => ref.invalidate(myTasksProvider),
              child: Text(l.retry),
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
                        ? l.tasksOfflineNoCopy
                        : l.tasksOfflineCopy(formatInstant(my.fetchedAt!)),
                    style: LvType.caption.copyWith(color: lv.statePending),
                  ),
                if (my.tasks.isEmpty)
                  EmptyState(
                    icon: LucideIcons.clipboardList,
                    title: l.tasksEmptyTitle,
                    body: l.tasksEmptyBody,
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
      // Kept on the phone first, so a press with no signal is not lost; sent now if a network is there.
      final sent = await ref
          .read(syncControllerProvider.notifier)
          .markTaskDone(widget.task.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sent ? context.l10n.tasksDone : context.l10n.tasksDoneQueued,
          ),
        ),
      );
      if (sent) ref.invalidate(myTasksProvider);
    } on Object catch (e) {
      if (mounted) setState(() => _error = _failure(context, e));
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
    final l = context.l10n;
    final t = widget.task;
    final open = t.status == TaskStatus.OPEN;
    final pending = ref.watch(taskCompletionsProvider).value?[t.id];
    final state = widget.overdue
        ? l.taskStatusOverdue
        : switch (t.status) {
            TaskStatus.OPEN => l.taskStatusOpen,
            TaskStatus.DONE => l.taskStatusDone,
            TaskStatus.CANCELLED => l.taskStatusCancelled,
          };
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
            '${t.dueAt != null ? ' · ${l.taskDue(formatInstant(t.dueAt!))}' : ''}',
            style: LvType.caption.copyWith(
              color: widget.overdue ? lv.stateMismatch : lv.textSecondary,
            ),
          ),
          Text(
            '${t.lat.toStringAsFixed(5)}, ${t.lon.toStringAsFixed(5)} · '
            '${l.taskRadius('${t.radiusM}')}',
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
                label: Text(l.taskAskCopilot),
              ),
            ),
          if (open && pending != null && !pending.refused)
            Row(
              spacing: LvSpace.s2,
              children: [
                Icon(LucideIcons.cloudUpload, size: 16, color: lv.statePending),
                Expanded(
                  child: Text(
                    l.taskDoneWaiting,
                    style: LvType.bodyS.copyWith(color: lv.statePending),
                  ),
                ),
              ],
            )
          else if (open && pending != null && pending.refused)
            Row(
              spacing: LvSpace.s2,
              children: [
                Expanded(
                  child: Text(
                    l.taskDoneRefused(
                      failureText(
                        l,
                        pending.lastErrorCode,
                        pending.lastErrorCode ?? '',
                      ),
                    ),
                    style: LvType.bodyS.copyWith(color: lv.stateMismatch),
                  ),
                ),
                TextButton(
                  onPressed: () => ref
                      .read(syncControllerProvider.notifier)
                      .dismissTaskDone(t.id),
                  child: Text(l.dismiss),
                ),
              ],
            )
          else if (open && t.can.complete)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: _busy ? null : _complete,
                child: Text(_busy ? l.saving : l.taskMarkDone),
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
    final l = context.l10n;
    return ref
        .watch(custodyInboxProvider)
        .when(
          loading: () => Center(
            child: CircularProgressIndicator(
              semanticsLabel: l.transfersLoading,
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
                  ? l.offlineTitle
                  : denied
                  ? l.transfersNoAccess
                  : l.transfersLoadFailed,
              body: offline
                  ? l.transfersOfflineBody
                  : failureText(l, f.code, f.message),
              action: denied
                  ? null
                  : OutlinedButton(
                      onPressed: () => ref.invalidate(custodyInboxProvider),
                      child: Text(l.retry),
                    ),
            );
          },
          data: (inbox) {
            final waiting = inbox.incoming
                .where((i) => i.pending != null)
                .toList();
            if (waiting.isEmpty) {
              return EmptyState(
                icon: LucideIcons.packageCheck,
                title: l.transfersEmptyTitle,
                body: l.transfersEmptyBody,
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
      final l = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            queued
                ? l.transferQueued
                : rejectReason == null
                ? l.transferAccepted
                : l.transferRejected,
          ),
        ),
      );
      ref.invalidate(custodyInboxProvider);
    } on Object catch (e) {
      if (mounted) setState(() => _error = _failure(context, e));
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
    final l = context.l10n;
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
                ? l.transferFrom(_org(l, p.fromOrg))
                : l.transferCourtAck,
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
                  child: Text(_busy ? l.transferRecording : l.transferAccept),
                ),
                OutlinedButton(
                  onPressed: _busy ? null : _reject,
                  child: Text(l.transferReject),
                ),
              ],
            )
          else
            Text(
              l.transferCourtOnWeb,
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
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.transferRejectTitle),
      content: TextField(
        controller: _c,
        autofocus: true,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: l.transferRejectReason,
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.back),
        ),
        FilledButton(
          onPressed: () {
            final r = _c.text.trim();
            if (r.length < 3) {
              setState(() => _error = l.transferRejectReasonShort);
              return;
            }
            Navigator.pop(context, r);
          },
          child: Text(l.transferRejectConfirm),
        ),
      ],
    );
  }
}
