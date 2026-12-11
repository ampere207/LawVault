import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';

/// Alerts for supervisors and case leads on the go (spec §11.7, §19.5). Read and acknowledge only; insider-threat
/// flags are reviewed on the web. A case lead receives only the integrity, custody and divergence alerts of their
/// cases (the API filters).
abstract interface class AlertsRepository {
  Future<AlertList> open();
  Future<void> acknowledge(String id);
}

class ApiAlertsRepository implements AlertsRepository {
  ApiAlertsRepository(this._api);
  final LawvaultApi _api;

  @override
  Future<AlertList> open() async {
    try {
      final r = await _api.getAlertsApi().listAlerts(status: 'open');
      return r.data!;
    } on Object catch (e) {
      throw CaptureFailure.from(e);
    }
  }

  @override
  Future<void> acknowledge(String id) async {
    try {
      await _api.getAlertsApi().ackAlert(id: id, alertAck: AlertAck());
    } on Object catch (e) {
      throw CaptureFailure.from(e);
    }
  }
}

final Provider<AlertsRepository> alertsRepositoryProvider =
    Provider<AlertsRepository>(
      (ref) => ApiAlertsRepository(ref.watch(apiProvider)),
    );

final FutureProvider<AlertList> openAlertsProvider =
    FutureProvider.autoDispose<AlertList>(
      (ref) => ref.watch(alertsRepositoryProvider).open(),
    );

/// Plain-language names; each storage condition keeps its own wording (availability ≠ integrity).
String alertKindLabel(AlertKind k) => switch (k) {
  AlertKind.INSIDER_SCORE => 'Unusual access pattern',
  AlertKind.DENY_BURST => 'Repeated denied requests',
  AlertKind.INTEGRITY_MISMATCH => 'Hash mismatch',
  AlertKind.OBJECT_MISSING => 'Stored copy missing',
  AlertKind.STORAGE_UNAVAILABLE => 'Storage not answering',
  AlertKind.APPROVAL_PENDING => 'Approval waiting',
  AlertKind.TRANSFER_NOT_ACCEPTED => 'Transfer not accepted',
  AlertKind.ANCHOR_FAILED => 'Public anchor failed',
  AlertKind.LEDGER_DIVERGENCE => 'Ledger and database disagree',
};

String alertSeverityLabel(AlertSeverity s) => switch (s) {
  AlertSeverity.CRITICAL => 'Critical',
  AlertSeverity.HIGH => 'High',
  AlertSeverity.WARN => 'Warning',
  AlertSeverity.INFO => 'Info',
};

/// Reasons attached to an insider-threat flag (value this day vs typical), in the server's order.
List<({String label, num value, num typical})> insiderReasons(Alert a) {
  final raw = a.anomaly?.details['reasons'];
  if (raw is! List) return const [];
  return [
    for (final r in raw)
      if (r is Map &&
          r['label'] is String &&
          r['value'] is num &&
          r['typical'] is num)
        (
          label: r['label'] as String,
          value: r['value'] as num,
          typical: r['typical'] as num,
        ),
  ];
}
