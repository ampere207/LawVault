import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/features/tasks/data/my_tasks.dart';

Task _task(
  String id, {
  String status = 'OPEN',
  String? due,
  String created = '2026-12-01T10:00:00.000Z',
}) => Task.fromJson({
  'id': id,
  'caseId': '0190c0de-0000-7000-8000-000000000001',
  'caseCode': 'LV-CASE-2026-0001',
  'title': 'Task $id',
  'kind': 'GENERAL',
  'instructions': null,
  'lat': 12.31,
  'lon': 76.63,
  'radiusM': 100,
  'assignee': null,
  'dueAt': due,
  'overdue': false,
  'status': status,
  'evidence': <Object>[],
  'completionNote': null,
  'completedAt': null,
  'completedBy': null,
  'createdBy': null,
  'createdAt': created,
  'updatedAt': created,
  'can': {'manage': false, 'complete': true},
});

void main() {
  test('a cached task round-trips through JSON (the offline copy)', () {
    final t = _task('a', due: '2026-12-02T09:00:00.000Z');
    final back = Task.fromJson(
      jsonDecode(jsonEncode(t.toJson())) as Map<String, dynamic>,
    );
    expect(back.id, 'a');
    expect(back.dueAt, DateTime.parse('2026-12-02T09:00:00.000Z'));
    expect(back.radiusM, 100);
  });

  test('open tasks first, by due time, undated last', () {
    final sorted = sortTasks([
      _task('done', status: 'DONE'),
      _task('undated'),
      _task('late', due: '2026-12-05T09:00:00.000Z'),
      _task('soon', due: '2026-12-02T09:00:00.000Z'),
    ]);
    expect(sorted.map((t) => t.id), ['soon', 'late', 'undated', 'done']);
  });

  test('overdue is recomputed on the phone', () {
    final t = _task('x', due: '2026-12-02T09:00:00.000Z');
    expect(isOverdue(t, DateTime.utc(2026, 12, 2, 8)), isFalse);
    expect(isOverdue(t, DateTime.utc(2026, 12, 2, 10)), isTrue);
    expect(
      isOverdue(
        _task('y', status: 'DONE', due: '2026-12-02T09:00:00.000Z'),
        DateTime.utc(2027),
      ),
      isFalse,
    );
  });
}
