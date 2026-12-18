import 'package:flutter_test/flutter_test.dart';
import 'package:noor_app/core/utils/hijri_utils.dart';

void main() {
  tearDown(() => HijriDate.offset = 0);

  test('aller-retour hégirien ↔ grégorien sur 3 ans', () {
    var d = DateTime(2025, 1, 1);
    for (var i = 0; i < 365 * 3; i++) {
      final h = HijriDate.fromGregorian(d);
      expect(h.toGregorian(), d, reason: 'pour $d ($h)');
      d = DateTime(d.year, d.month, d.day + 1);
    }
  });

  test('1 Muharram 1446 ≈ 7 juillet 2024 (±1 jour)', () {
    final g = const HijriDate(hYear: 1446, hMonth: 1, hDay: 1).toGregorian();
    expect(
        g.difference(DateTime(2024, 7, 7)).inDays.abs(), lessThanOrEqualTo(1));
  });

  test('le décalage utilisateur décale la date hégirienne', () {
    final d = DateTime(2026, 3, 10);
    final base = HijriDate.fromGregorian(d);
    HijriDate.offset = 1;
    final shifted = HijriDate.fromGregorian(d);
    expect(shifted, HijriDate.fromGregorian(DateTime(2026, 3, 10)));
    HijriDate.offset = 0;
    expect(shifted, HijriDate.fromGregorian(DateTime(2026, 3, 11)));
    expect(shifted == base, isFalse);
  });

  test('les événements discutés peuvent être masqués', () {
    final all = HijriUtils.eventsForYear(1448);
    final filtered = HijriUtils.eventsForYear(1448, includeDebated: false);
    expect(all.length - filtered.length, 3);
    expect(filtered.any((e) => e.event.nameFr == 'Aïd al-Fitr'), isTrue);
  });
}
