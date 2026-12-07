import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/features/legal/presentation/legal_screen.dart';

void main() {
  test('splits matched words out of a server excerpt', () {
    expect(excerptParts('Whoever ⟦breaks⟧ the ⟦tape⟧'), [
      (text: 'Whoever ', match: false),
      (text: 'breaks', match: true),
      (text: ' the ', match: false),
      (text: 'tape', match: true),
    ]);
    expect(excerptParts('no marks'), [(text: 'no marks', match: false)]);
  });
}
