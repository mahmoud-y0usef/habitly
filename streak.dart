String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Current streak: consecutive completed days ending today, or ending yesterday
/// if today is not done yet (the streak is still alive until the day ends).
int currentStreak(Set<String> done, DateTime today) {
  var day = DateTime(today.year, today.month, today.day);
  if (!done.contains(dayKey(day))) day = day.subtract(const Duration(days: 1));
  var n = 0;
  while (done.contains(dayKey(day))) {
    n++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return n;
}

int bestStreak(Set<String> done) {
  final days = done.map(DateTime.parse).toList()..sort();
  var best = 0, run = 0;
  DateTime? prev;
  for (final d in days) {
    run = (prev != null && DateTime(d.year, d.month, d.day - 1) == prev) ? run + 1 : 1;
    if (run > best) best = run;
    prev = d;
  }
  return best;
}

/// Completion ratio over the last [days] days ending today (0.0 to 1.0).
double completionRate(Set<String> done, DateTime today, {int days = 7}) {
  var hit = 0;
  for (var i = 0; i < days; i++) {
    if (done.contains(dayKey(DateTime(today.year, today.month, today.day - i)))) hit++;
  }
  return hit / days;
}
