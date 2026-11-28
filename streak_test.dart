import 'package:flutter_test/flutter_test.dart';
import 'package:habitly/streak.dart';

void main() {
  final today = DateTime(2026, 11, 28);
  Set<String> days(List<int> o) => o.map((n) => dayKey(DateTime(2026, 11, 28 - n))).toSet();

  test('streak counts back from today', () => expect(currentStreak(days([0, 1, 2]), today), 3));
  test('streak stays alive when today is not done yet', () => expect(currentStreak(days([1, 2]), today), 2));
  test('streak breaks on a gap', () => expect(currentStreak(days([0, 2, 3]), today), 1));
  test('no days gives zero', () => expect(currentStreak({}, today), 0));
  test('streak crosses month boundary', () {
    final t = DateTime(2026, 12, 2);
    final d = {'2026-12-02', '2026-12-01', '2026-11-30', '2026-11-29'};
    expect(currentStreak(d, t), 4);
  });
  test('best streak finds the longest run', () => expect(bestStreak(days([0, 1, 5, 6, 7, 8, 12])), 4));
  test('completion rate over 7 days', () => expect(completionRate(days([0, 1, 2, 3]), today), closeTo(4 / 7, 1e-9)));
}
