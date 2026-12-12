import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/features/capture/presentation/capture_screen.dart';
import 'package:lawvault_mobile/features/queue/application/queue_providers.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';
import 'package:lawvault_mobile/features/tasks/data/my_tasks.dart';
import 'package:material_ui/material_ui.dart';

const _case1 = '0190c0de-0000-7000-8000-000000000001';
const _case2 = '0190c0de-0000-7000-8000-000000000002';

Task _task(String id, String caseId, {String status = 'OPEN'}) =>
    Task.fromJson({
      'id': id,
      'caseId': caseId,
      'caseCode': 'LV-CASE',
      'title': 'Task $id',
      'kind': 'GENERAL',
      'instructions': null,
      'lat': 12.31,
      'lon': 76.63,
      'radiusM': 100,
      'assignee': null,
      'dueAt': null,
      'overdue': false,
      'status': status,
      'evidence': <Object>[],
      'completionNote': null,
      'completedAt': null,
      'completedBy': null,
      'createdBy': null,
      'createdAt': '2026-12-01T10:00:00.000Z',
      'updatedAt': '2026-12-01T10:00:00.000Z',
      'can': {'manage': false, 'complete': true},
    });

Future<void> _pump(WidgetTester t, {required bool enrolled}) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final now = DateTime(2026, 12, 12);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        captureCasesProvider.overrideWith(
          (ref) async => (
            cases: [
              CachedCase(
                id: _case1,
                code: 'LV-C-1',
                title: 'One',
                fetchedAt: now,
              ),
              CachedCase(
                id: _case2,
                code: 'LV-C-2',
                title: 'Two',
                fetchedAt: now,
              ),
            ],
            offline: true,
          ),
        ),
        myTasksProvider.overrideWith(
          (ref) async => (
            tasks: [
              _task('a', _case1),
              _task('b', _case1, status: 'DONE'),
              _task('c', _case2),
            ],
            offline: true,
            fetchedAt: now,
          ),
        ),
        phoneEnrolledProvider.overrideWith((ref) async => enrolled),
      ],
      child: MaterialApp(
        theme: buildLvTheme(Brightness.light),
        home: const Scaffold(body: CaptureScreen()),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _chooseCase(WidgetTester t, String label) async {
  await t.tap(find.text('Case'));
  await t.pumpAndSettle();
  await t.tap(find.text(label).last);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('offers only the open tasks of the chosen case', (t) async {
    await _pump(t, enrolled: true);
    expect(find.text('Task (optional)'), findsNothing, reason: 'no case yet');

    await _chooseCase(t, 'LV-C-1 · One');
    expect(find.text('Task (optional)'), findsOneWidget);
    expect(find.text('No task'), findsOneWidget, reason: 'the default');
    await t.tap(find.text('No task'));
    await t.pumpAndSettle();
    expect(find.text('Task a'), findsWidgets);
    expect(find.text('Task b'), findsNothing, reason: 'done');
    expect(find.text('Task c'), findsNothing, reason: 'other case');
    await t.tap(find.text('Task a').last);
    await t.pumpAndSettle();

    // Another case clears the choice and lists that case's tasks.
    await _chooseCase(t, 'LV-C-2 · Two');
    expect(find.text('Task a'), findsNothing);
    expect(find.text('No task'), findsOneWidget);
  });

  testWidgets('an unenrolled phone is told why it cannot link a task', (
    t,
  ) async {
    await _pump(t, enrolled: false);
    await _chooseCase(t, 'LV-C-1 · One');
    expect(find.text('Task (optional)'), findsNothing);
    expect(
      find.text(
        'Enrol this phone (Me) to link a capture to one of your tasks.',
      ),
      findsOneWidget,
    );
  });
}
