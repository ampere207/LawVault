import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/copilot/data/copilot_repository.dart';
import 'package:lawvault_mobile/features/copilot/presentation/copilot_sheet.dart';
import 'package:material_ui/material_ui.dart';

const _case = '0193a1b2-0000-7000-8000-00000000ca5e';
const _ev = '0193a1b2-0000-7000-8000-0000000000e1';

Map<String, dynamic> _answer({
  bool notFound = false,
  bool legal = false,
  String engine = 'OLLAMA',
  List<Map<String, dynamic>>? segments,
  List<Map<String, dynamic>>? actions,
}) => {
  'intent': 'QA',
  'segments':
      segments ??
      [
        {
          'text':
              'Vehicle KA-09-AB-1234 crosses lane 3 at 14:22 (device clock claim).',
          'truth': 'FACT',
          'citations': ['LV-EV-2026-000001'],
        },
        {
          'text': 'Suggestion: Collect the toll plaza CCTV for 14:00 to 15:00',
          'truth': 'SUGGESTION',
          'citations': ['LV-EV-2026-000001'],
        },
      ],
  'citations': [
    {
      'ref': 'LV-EV-2026-000001',
      'kind': 'EVIDENCE',
      'targetId': _ev,
      'label': 'Toll CCTV still',
    },
  ],
  'actions':
      actions ??
      [
        {
          'kind': 'CREATE_TASK',
          'label': 'Create task…',
          'title': 'Collect the toll plaza CCTV for 14:00 to 15:00',
          'instructions': 'Proposed by the copilot from LV-EV-2026-000001.',
          'lat': 12.31,
          'lon': 76.63,
          'basedOn': 'LV-EV-2026-000001',
        },
        {'kind': 'DELETE_EVIDENCE', 'label': 'Delete', 'evidenceId': _ev},
      ],
  'notFound': notFound,
  'legal': legal,
  'engine': engine,
  'model': 'qwen2.5:3b',
  'external': engine == 'ANTHROPIC',
  'dropped': 1,
  'latencyMs': 900,
};

Map<String, dynamic> _answerEvent(Map<String, dynamic> a) => {
  'type': 'answer',
  'message': {
    'id': 'm1',
    'role': 'ASSISTANT',
    'text': null,
    'answer': a,
    'createdAt': '2026-12-08T10:00:00.000Z',
  },
};

class _FakeRepo implements CopilotRepository {
  _FakeRepo(this.events, {this.openError});
  final List<Map<String, dynamic>> events;
  final Exception? openError;
  final asked = <String>[];
  final created = <CreateTaskAction>[];

  @override
  Future<String> openSession(String caseId) async {
    if (openError case final e?) throw e;
    return 's1';
  }

  @override
  Stream<CopilotEvent> ask(String sessionId, String question) {
    asked.add(question);
    return Stream.fromIterable(events.map(decodeEvent));
  }

  @override
  Future<void> createTask(String caseId, CreateTaskAction task) async =>
      created.add(task);
}

Future<void> _pump(WidgetTester t, _FakeRepo repo) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [copilotRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        theme: buildLvTheme(Brightness.light),
        home: const Scaffold(
          body: CopilotSheet(caseId: _case, caseCode: 'LV-CASE-2026-0001'),
        ),
      ),
    ),
  );
}

void main() {
  group('SSE and decoding', () {
    test(
      'splits frames across chunk boundaries and decodes each event type',
      () async {
        final body = [
          {'type': 'status', 'stage': 'RETRIEVING'},
          _answerEvent(_answer()),
          {
            'type': 'error',
            'code': 'COPILOT_UNAVAILABLE',
            'title': 'The AI service is not reachable',
          },
        ].map((e) => 'data: ${jsonEncode(e)}\r\n\r\n').join();
        final bytes = utf8.encode(body);
        final chunks = [
          bytes.sublist(0, 7),
          bytes.sublist(7, 200),
          bytes.sublist(200),
        ];
        final events = await sseFrames(
          Stream.fromIterable(chunks),
        ).map(decodeEvent).toList();
        expect(events, hasLength(3));
        expect((events[0] as CopilotStage).stage, 'RETRIEVING');
        final a = (events[1] as CopilotReply).answer;
        expect(a.segments, hasLength(2));
        expect(a.citations.single.targetId, _ev);
        // Unknown action kinds are dropped (whitelist); CREATE_TASK keeps its location.
        expect(a.actions, hasLength(1));
        expect((a.actions.single as CreateTaskAction).lat, 12.31);
        expect((events[2] as CopilotError).code, 'COPILOT_UNAVAILABLE');
      },
    );
  });

  group('CopilotSheet', () {
    testWidgets(
      'asks and shows truth-tagged sentences, citations, the engine and removed sentences',
      (t) async {
        final repo = _FakeRepo([
          {'type': 'status', 'stage': 'RETRIEVING'},
          _answerEvent(_answer()),
        ]);
        await _pump(t, repo);
        expect(find.text('Ask about this case'), findsWidgets);
        await t.enterText(find.byType(TextField), 'What happened at 2 pm?');
        await t.tap(find.widgetWithText(FilledButton, 'Ask'));
        await t.pumpAndSettle();
        expect(repo.asked, ['What happened at 2 pm?']);
        expect(find.textContaining('crosses lane 3'), findsOneWidget);
        expect(find.text('From records'), findsOneWidget);
        expect(find.text('Suggestion'), findsOneWidget);
        expect(find.text('LV-EV-2026-000001'), findsNWidgets(2));
        expect(find.textContaining('Local AI · qwen2.5:3b'), findsOneWidget);
        expect(
          find.textContaining('1 unsupported sentence(s) removed'),
          findsOneWidget,
        );

        await t.tap(find.text('LV-EV-2026-000001').first);
        await t.pumpAndSettle();
        expect(find.textContaining('Toll CCTV still'), findsOneWidget);
      },
    );

    testWidgets('creates a suggested task only after confirmation', (t) async {
      final repo = _FakeRepo([_answerEvent(_answer())]);
      await _pump(t, repo);
      await t.tap(find.text('Give me a briefing on this case'));
      await t.pumpAndSettle();
      await t.tap(find.text('Create task…'));
      await t.pumpAndSettle();
      expect(repo.created, isEmpty);
      expect(find.text('Create this task?'), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, 'Create task'));
      await t.pumpAndSettle();
      expect(
        repo.created.single.title,
        'Collect the toll plaza CCTV for 14:00 to 15:00',
      );
      expect(find.text('Task created'), findsOneWidget);
    });

    testWidgets('a task without a location is not offered as a button', (
      t,
    ) async {
      final repo = _FakeRepo([
        _answerEvent(
          _answer(
            actions: [
              {
                'kind': 'CREATE_TASK',
                'label': 'Create task…',
                'title': 'Interview the toll operator',
              },
            ],
          ),
        ),
      ]);
      await _pump(t, repo);
      await t.tap(find.text('What should we do next?'));
      await t.pumpAndSettle();
      expect(find.text('Create task…'), findsNothing);
      expect(find.textContaining('It needs a location'), findsOneWidget);
    });

    testWidgets('not found, legal counsel note, and external engine', (
      t,
    ) async {
      final repo = _FakeRepo([
        _answerEvent(
          _answer(
            notFound: true,
            legal: true,
            engine: 'ANTHROPIC',
            segments: [
              {
                'text': 'Not found in available records.',
                'truth': 'FACT',
                'citations': <String>[],
              },
            ],
            actions: [],
          ),
        ),
      ]);
      await _pump(t, repo);
      await t.enterText(find.byType(TextField), 'What does BNS 999 say?');
      await t.testTextInput.receiveAction(TextInputAction.send);
      await t.pumpAndSettle();
      expect(find.text('Not found in available records.'), findsOneWidget);
      expect(find.textContaining('Not legal advice'), findsOneWidget);
      expect(find.textContaining('External AI'), findsOneWidget);
      expect(find.text('From records'), findsNothing);
    });

    testWidgets('stream error, offline and permission-denied states', (
      t,
    ) async {
      final repo = _FakeRepo([
        {
          'type': 'error',
          'code': 'COPILOT_UNAVAILABLE',
          'title': 'The AI service is not reachable',
        },
      ]);
      await _pump(t, repo);
      await t.tap(find.text('Give me a briefing on this case'));
      await t.pumpAndSettle();
      expect(find.text('The AI service is not reachable'), findsOneWidget);

      await _pump(
        t,
        _FakeRepo(
          const [],
          openError: const CaptureFailure('OFFLINE', 'offline'),
        ),
      );
      await t.tap(find.text('Give me a briefing on this case'));
      await t.pumpAndSettle();
      expect(find.textContaining('You’re offline'), findsOneWidget);

      await _pump(
        t,
        _FakeRepo(const [], openError: const CaptureFailure('HTTP_403', 'no')),
      );
      await t.tap(find.text('Give me a briefing on this case'));
      await t.pumpAndSettle();
      expect(
        find.text('You don’t have copilot access to this case.'),
        findsOneWidget,
      );
    });
  });
}
