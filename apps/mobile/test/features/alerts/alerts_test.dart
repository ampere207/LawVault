import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/design_system/lv_theme.dart';
import 'package:lawvault_mobile/features/alerts/data/alerts_repository.dart';
import 'package:lawvault_mobile/features/alerts/presentation/alerts_screen.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:material_ui/material_ui.dart';

Map<String, Object?> _alert(
  String id,
  String severity,
  String kind,
  String message, {
  Map<String, Object?>? anomaly,
  String? evidenceCode,
}) => {
  'id': id,
  'severity': severity,
  'kind': kind,
  'message': message,
  'caseId': null,
  'evidenceId': evidenceCode == null
      ? null
      : '0193a1b2-0000-7000-8000-0000000000e1',
  'evidenceCode': evidenceCode,
  'subject': null,
  'anomaly': anomaly,
  'details': <String, Object?>{},
  'createdAt': '2026-12-12T20:40:00Z',
  'ackAt': null,
  'ackBy': null,
  'ackNote': null,
};

final Map<String, Object?> _flag = {
  'id': '0193a1b2-0000-7000-8000-0000000000a1',
  'caseId': null,
  'evidence': null,
  'kind': 'INSIDER_ACCESS',
  'rule': 'insider-iforest:2026-12-12',
  'score': 0.71,
  'summary': 'Unusual access pattern, flagged for supervisor review',
  'details': {
    'reasons': [
      {'label': 'evidence items viewed', 'value': 64, 'typical': 22},
      {'label': 'denied requests', 'value': 12, 'typical': 2},
    ],
  },
  'limitations': 'Not a finding of misconduct.',
  'engine': 'insider-iforest',
  'modelVersion': 'insider-iforest-1.0',
  'jobId': null,
  'status': 'OPEN',
  'reviewNote': null,
  'reviewedBy': null,
  'reviewedAt': null,
  'createdAt': '2026-12-12T20:40:00Z',
};

AlertList _list(List<Map<String, Object?>> items) => AlertList.fromJson({
  'items': items,
  'counts': {'open': items.length, 'openHigh': items.length},
});

class _FakeRepo implements AlertsRepository {
  _FakeRepo(this.items, {this.fail});
  List<Map<String, Object?>> items;
  final CaptureFailure? fail;
  final acked = <String>[];

  @override
  Future<AlertList> open() async {
    if (fail != null) throw fail!;
    return _list(items);
  }

  @override
  Future<void> acknowledge(String id) async {
    acked.add(id);
    items = items.where((a) => a['id'] != id).toList();
  }
}

Future<void> _pump(WidgetTester t, _FakeRepo repo) async {
  t.view.physicalSize = const Size(1170, 2532);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [alertsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        theme: buildLvTheme(Brightness.light),
        home: const AlertsScreen(),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  test('reads insider reasons and names each condition differently', () {
    final a = Alert.fromJson(
      _alert('a', 'HIGH', 'INSIDER_SCORE', 'flagged', anomaly: _flag),
    );
    expect(insiderReasons(a), [
      (label: 'evidence items viewed', value: 64, typical: 22),
      (label: 'denied requests', value: 12, typical: 2),
    ]);
    expect(
      alertKindLabel(AlertKind.STORAGE_UNAVAILABLE),
      isNot(alertKindLabel(AlertKind.OBJECT_MISSING)),
    );
    expect(
      alertKindLabel(AlertKind.OBJECT_MISSING),
      isNot(alertKindLabel(AlertKind.INTEGRITY_MISMATCH)),
    );
  });

  testWidgets(
    'lists alerts with reasons and acknowledges only after confirming',
    (t) async {
      final repo = _FakeRepo([
        _alert(
          '0193a1b2-0000-7000-8000-0000000000b2',
          'CRITICAL',
          'INTEGRITY_MISMATCH',
          'No stored copy matches the registered SHA-256',
          evidenceCode: 'LV-EV-2026-000001',
        ),
        _alert(
          '0193a1b2-0000-7000-8000-0000000000b1',
          'HIGH',
          'INSIDER_SCORE',
          'Insider-threat model flagged the activity of Kavya for review',
          anomaly: _flag,
        ),
      ]);
      await _pump(t, repo);
      expect(find.text('Hash mismatch'), findsOneWidget);
      expect(find.text('Unusual access pattern'), findsOneWidget);
      expect(
        find.text('evidence items viewed: 64 (typical up to 22)'),
        findsOneWidget,
      );
      expect(find.textContaining('Review on the web'), findsOneWidget);
      expect(
        find.textContaining(RegExp('guilty|proven|malicious')),
        findsNothing,
      );

      await t.tap(find.text('Acknowledge').first);
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(repo.acked, isEmpty);

      await t.tap(find.text('Acknowledge').first);
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Acknowledge'));
      await t.pumpAndSettle();
      expect(repo.acked, ['0193a1b2-0000-7000-8000-0000000000b2']);
      expect(find.text('Hash mismatch'), findsNothing);
    },
  );

  testWidgets('empty, offline and not-a-recipient states', (t) async {
    await _pump(t, _FakeRepo([]));
    expect(find.text('No open alerts'), findsOneWidget);
    await _pump(
      t,
      _FakeRepo([], fail: const CaptureFailure('OFFLINE', 'No connection')),
    );
    expect(find.text('You’re offline'), findsOneWidget);
    await _pump(
      t,
      _FakeRepo([], fail: const CaptureFailure('FORBIDDEN', 'Not allowed')),
    );
    expect(
      find.text('Alerts go to supervisors and case leads'),
      findsOneWidget,
    );
  });
}
