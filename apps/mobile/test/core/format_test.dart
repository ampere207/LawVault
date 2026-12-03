import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/core/design_system/format.dart';

// Same expectations as apps/web/src/lib/format.test.ts.
void main() {
  test('Asia/Kolkata with IST', () {
    expect(
      formatInstant(DateTime.parse('2026-03-14T08:33:22Z')),
      '14 Mar 2026, 14:03:22 IST',
    );
    expect(
      formatInstant(DateTime.parse('2026-03-14T08:33:22Z'), compact: true),
      '14:03:22',
    );
  });

  test('uncertainty', () {
    expect(formatUncertainty(2), '±2 s');
    expect(formatUncertainty(180), '±3 min');
    expect(formatUncertainty(3600), '±1 h');
    expect(formatUncertainty(null), isNull);
  });
}
