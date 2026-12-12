import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/components/chips.dart';
import 'package:lawvault_mobile/core/design_system/components/empty_state.dart';
import 'package:lawvault_mobile/core/design_system/domain.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/core/design_system/tokens/lv_tokens.g.dart';
import 'package:lawvault_mobile/core/failure_text.dart';
import 'package:lawvault_mobile/core/l10n.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/copilot/data/copilot_repository.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the case copilot as a full-height sheet (spec §19.5: shared view, sheet on mobile).
Future<void> showCopilotSheet(
  BuildContext context, {
  required String caseId,
  required String caseCode,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => FractionallySizedBox(
    heightFactor: 0.94,
    child: CopilotSheet(caseId: caseId, caseCode: caseCode),
  ),
);

// Kept in English: the copilot's intent rules and retrieval read English (the UI says so in other languages).
const _examples = [
  'Give me a briefing on this case',
  'What happened between 14:00 and 15:00?',
  'What should we do next?',
];

String _stageText(AppLocalizations t, String stage) => switch (stage) {
  'RETRIEVING' => t.copilotStageRetrieving,
  'GENERATING' => t.copilotStageGenerating,
  'VERIFYING' => t.copilotStageVerifying,
  _ => t.copilotWorking,
};

class _Turn {
  _Turn(this.question);
  final String question;
  String stage = 'RETRIEVING';
  CopilotReplyAnswer? answer;
  CaptureFailure? error;
}

/// Read-only, case-scoped questions. Answers are plain text; every fact cites a record of this case.
class CopilotSheet extends ConsumerStatefulWidget {
  const CopilotSheet({required this.caseId, required this.caseCode, super.key});
  final String caseId;
  final String caseCode;

  @override
  ConsumerState<CopilotSheet> createState() => _CopilotSheetState();
}

class _CopilotSheetState extends ConsumerState<CopilotSheet> {
  final _input = TextEditingController();
  final _turns = <_Turn>[];
  String? _sessionId;
  bool _busy = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _ask(String raw) async {
    final q = raw.trim();
    if (q.isEmpty || _busy) return;
    final turn = _Turn(q);
    setState(() {
      _busy = true;
      _turns.add(turn);
      _input.clear();
    });
    final repo = ref.read(copilotRepositoryProvider);
    try {
      _sessionId ??= await repo.openSession(widget.caseId);
      await for (final e in repo.ask(_sessionId!, q)) {
        if (!mounted) return;
        setState(() {
          switch (e) {
            case CopilotStage(:final stage):
              turn.stage = stage;
            case CopilotReply(:final answer):
              turn.answer = answer;
            case CopilotError(:final code, :final title):
              turn.error = CaptureFailure(code, title);
          }
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => turn.error = CaptureFailure.from(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final t = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              LvSpace.s6,
              0,
              LvSpace.s2,
              LvSpace.s3,
            ),
            child: Row(
              children: [
                Icon(LucideIcons.sparkles, color: lv.truthSuggested),
                const SizedBox(width: LvSpace.s2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          t.copilotTitle,
                          style: LvType.heading.copyWith(color: lv.textPrimary),
                        ),
                      ),
                      Text(
                        t.copilotSubtitle(widget.caseCode),
                        style: LvType.caption.copyWith(color: lv.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: t.copilotClose,
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(LucideIcons.x),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: lv.lineSubtle),
          Expanded(
            child: _turns.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(LvSpace.s6),
                    children: [
                      EmptyState(
                        icon: LucideIcons.messageSquareText,
                        title: t.copilotAskAbout,
                        body: t.localeName == 'en'
                            ? t.copilotEmptyBody
                            : '${t.copilotEmptyBody} ${t.copilotEnglishOnly}',
                      ),
                      const SizedBox(height: LvSpace.s4),
                      for (final q in _examples)
                        Padding(
                          padding: const EdgeInsets.only(bottom: LvSpace.s2),
                          child: OutlinedButton(
                            onPressed: () => _ask(q),
                            child: Text(q),
                          ),
                        ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(LvSpace.s4),
                    children: [
                      for (final t in _turns)
                        _TurnView(turn: t, caseId: widget.caseId),
                    ],
                  ),
          ),
          Divider(height: 1, color: lv.lineSubtle),
          Padding(
            padding: const EdgeInsets.all(LvSpace.s3),
            child: Row(
              spacing: LvSpace.s2,
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    enabled: !_busy,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 1000,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _ask,
                    decoration: InputDecoration(
                      labelText: t.copilotAskAbout,
                      counterText: '',
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: _busy ? null : () => _ask(_input.text),
                  child: Text(_busy ? t.copilotAsking : t.copilotAsk),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TurnView extends StatelessWidget {
  const _TurnView({required this.turn, required this.caseId});
  final _Turn turn;
  final String caseId;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final a = turn.answer;
    final err = turn.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: LvSpace.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LvSpace.s3,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.all(LvSpace.s3),
              decoration: BoxDecoration(
                color: lv.bgOverlay,
                borderRadius: BorderRadius.circular(LvRadius.rCard),
              ),
              child: Text(
                turn.question,
                style: LvType.bodyS.copyWith(color: lv.textPrimary),
              ),
            ),
          ),
          if (err != null)
            _ErrorView(failure: err)
          else if (a == null)
            Semantics(
              liveRegion: true,
              child: Row(
                spacing: LvSpace.s2,
                children: [
                  const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  Expanded(
                    child: Text(
                      _stageText(context.l10n, turn.stage),
                      style: LvType.caption.copyWith(color: lv.textSecondary),
                    ),
                  ),
                ],
              ),
            )
          else
            _AnswerView(answer: a, caseId: caseId),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.failure});
  final CaptureFailure failure;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final t = context.l10n;
    final offline = failure.code == 'OFFLINE';
    final denied =
        failure.code == 'HTTP_403' ||
        failure.code == 'FORBIDDEN' ||
        failure.code == 'SCOPE_CASE';
    final text = offline
        ? t.copilotOffline
        : denied
        ? t.copilotDenied
        : failureText(t, failure.code, failure.message);
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: LvSpace.s2,
        children: [
          Icon(
            offline
                ? LucideIcons.wifiOff
                : denied
                ? LucideIcons.lock
                : LucideIcons.triangleAlert,
            size: 18,
            color: lv.stateMismatch,
          ),
          Expanded(
            child: Text(
              text,
              style: LvType.bodyS.copyWith(color: lv.stateMismatch),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerView extends StatelessWidget {
  const _AnswerView({required this.answer, required this.caseId});
  final CopilotReplyAnswer answer;
  final String caseId;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final t = context.l10n;
    final byRef = {for (final c in answer.citations) c.ref: c};
    final engine = switch (answer.engine) {
      'OLLAMA' => t.copilotEngineLocal(answer.model),
      'ANTHROPIC' => t.copilotEngineExternal(answer.model),
      _ => t.copilotEngineNone,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LvSpace.s3,
      children: [
        if (answer.legal)
          Container(
            padding: const EdgeInsets.all(LvSpace.s3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(LvRadius.rCard),
              border: Border.all(color: lv.statePending),
            ),
            child: Text(
              t.copilotLegalBanner,
              style: LvType.caption.copyWith(color: lv.textPrimary),
            ),
          ),
        for (final s in answer.segments)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: LvSpace.s1,
            children: [
              if (!answer.notFound)
                switch (s.truth) {
                  CopilotTruth.FACT => TruthTag(
                    level: TruthLevel.observed,
                    label: t.copilotTruthFact,
                  ),
                  CopilotTruth.INFERENCE => TruthTag(
                    level: TruthLevel.suggested,
                    label: t.copilotTruthInference,
                  ),
                  _ => TruthTag(
                    level: TruthLevel.suggested,
                    label: t.copilotTruthSuggestion,
                  ),
                },
              Text(s.text, style: LvType.bodyS.copyWith(color: lv.textPrimary)),
              if (s.citations.isNotEmpty)
                Wrap(
                  spacing: LvSpace.s1,
                  runSpacing: LvSpace.s1,
                  children: [
                    for (final r in s.citations)
                      _CitationChip(refId: r, citation: byRef[r]),
                  ],
                ),
            ],
          ),
        for (final act in answer.actions)
          _ActionView(action: act, caseId: caseId, byRef: byRef),
        Text(
          [
            engine,
            if (answer.dropped > 0) t.copilotDropped(answer.dropped),
          ].join(' · '),
          style: LvType.caption.copyWith(color: lv.textSecondary),
        ),
      ],
    );
  }
}

/// Peek at what a citation points to (the mobile app has no evidence viewer; full detail is on the web).
Future<void> _peek(BuildContext context, String ref, CopilotCitation? c) =>
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ref, style: LvType.mono),
        content: Text(
          c == null
              ? ctx.l10n.copilotRefMissing
              : '${c.label}\n\n${ctx.l10n.copilotRefOpenWeb}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l10n.close),
          ),
        ],
      ),
    );

class _CitationChip extends StatelessWidget {
  const _CitationChip({required this.refId, required this.citation});
  final String refId;
  final CopilotCitation? citation;

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    return Semantics(
      button: true,
      label: context.l10n.copilotCitation(refId),
      child: InkWell(
        borderRadius: BorderRadius.circular(LvRadius.rFull),
        onTap: () => _peek(context, refId, citation),
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(
            horizontal: LvSpace.s2,
            vertical: LvSpace.s1,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LvRadius.rFull),
            border: Border.all(color: lv.lineStrong),
          ),
          child: Text(
            refId,
            style: LvType.mono.copyWith(color: lv.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _ActionView extends ConsumerStatefulWidget {
  const _ActionView({
    required this.action,
    required this.caseId,
    required this.byRef,
  });
  final ProposedAction action;
  final String caseId;
  final Map<String, CopilotCitation> byRef;

  @override
  ConsumerState<_ActionView> createState() => _ActionViewState();
}

class _ActionViewState extends ConsumerState<_ActionView> {
  bool _busy = false;
  bool _done = false;
  String? _error;

  Future<void> _createTask(CreateTaskAction t) async {
    final l = context.l10n;
    final at = l.copilotCreateTaskAt(
      t.lat!.toStringAsFixed(5),
      t.lon!.toStringAsFixed(5),
    );
    final from = t.basedOn != null
        ? ' ${l.copilotCreateTaskFrom(t.basedOn!)}'
        : '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.copilotCreateTaskTitle),
        content: Text('${t.title}\n\n$at$from. ${l.copilotCreateTaskNote}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.back),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.copilotCreateTask),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(copilotRepositoryProvider).createTask(widget.caseId, t);
      if (mounted) setState(() => _done = true);
    } on Object catch (e) {
      if (mounted) {
        final f = CaptureFailure.from(e);
        setState(() => _error = failureText(context.l10n, f.code, f.message));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lv = context.lv;
    final l = context.l10n;
    final caption = LvType.caption.copyWith(color: lv.textSecondary);
    final a = widget.action;
    final body = switch (a) {
      CreateTaskAction() when _done => Text(
        l.copilotTaskCreated,
        style: LvType.bodyS.copyWith(color: lv.stateVerified),
      ),
      CreateTaskAction(lat: != null, lon: != null) => OutlinedButton.icon(
        onPressed: _busy ? null : () => _createTask(a),
        icon: const Icon(LucideIcons.clipboardPlus),
        label: Text(_busy ? l.copilotCreating : l.copilotCreateTaskMore),
      ),
      CreateTaskAction(:final title) => Text(
        l.copilotTaskNeedsPlace(title),
        style: caption,
      ),
      OpenEvidenceAction(:final ref) => OutlinedButton.icon(
        onPressed: () => _peek(context, ref, widget.byRef[ref]),
        icon: const Icon(LucideIcons.fileSearch),
        label: Text(a.label),
      ),
      ReviewCorrelationAction(:final ref) => Text(
        l.copilotReviewCorrelation(ref),
        style: caption,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: LvSpace.s1,
      children: [
        body,
        if (_error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              _error!,
              style: LvType.bodyS.copyWith(color: lv.stateMismatch),
            ),
          ),
      ],
    );
  }
}
