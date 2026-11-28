import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'habit.dart';
import 'streak.dart';

void main() => runApp(const HabitlyApp());

class HabitlyApp extends StatelessWidget {
  const HabitlyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Habitly',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B5BD6), brightness: Brightness.dark),
          useMaterial3: true,
        ),
        home: const HabitsPage(),
      );
}

class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key, this.now});
  final DateTime? now;
  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  static const _key = 'habitly.habits.v1';
  List<Habit> habits = [];
  bool loaded = false;
  DateTime get today => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    setState(() {
      habits = raw == null ? _sample() : Habit.decodeAll(raw);
      loaded = true;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, Habit.encodeAll(habits));
  }

  List<Habit> _sample() {
    Set<String> days(List<int> offsets) =>
        offsets.map((o) => dayKey(DateTime(today.year, today.month, today.day - o))).toSet();
    return [
      Habit(id: 'a', name: 'Read 20 pages', emoji: '📚', done: days([0, 1, 2, 3, 4, 6, 7, 8])),
      Habit(id: 'b', name: 'Workout', emoji: '🏋️', done: days([1, 2, 4, 5, 8])),
      Habit(id: 'c', name: 'Drink water', emoji: '💧', done: days([0, 1, 2, 3, 4, 5, 6, 7, 8, 9])),
      Habit(id: 'd', name: 'Learn Flutter', emoji: '💙', done: days([1, 3, 5])),
    ];
  }

  void _toggle(Habit h) {
    final k = dayKey(today);
    setState(() => h.done.contains(k) ? h.done.remove(k) : h.done.add(k));
    _save();
  }

  Future<void> _add() async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New habit'),
        content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'e.g. Meditate 10 min')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    setState(() => habits.add(Habit(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name, emoji: '✨')));
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final k = dayKey(today);
    final doneToday = habits.where((h) => h.done.contains(k)).length;
    final progress = habits.isEmpty ? 0.0 : doneToday / habits.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Habitly'), centerTitle: false),
      floatingActionButton: FloatingActionButton.extended(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Habit')),
      body: !loaded
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    _Summary(done: doneToday, total: habits.length, progress: progress),
                    const SizedBox(height: 12),
                    for (final h in habits) _HabitCard(habit: h, today: today, onToggle: () => _toggle(h)),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.done, required this.total, required this.progress});
  final int done, total;
  final double progress;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(alignment: Alignment.center, children: [
              CircularProgressIndicator(value: progress, strokeWidth: 7, backgroundColor: cs.onPrimaryContainer.withValues(alpha: .15)),
              Text('${(progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Today', style: TextStyle(fontSize: 13)),
              Text('$done of $total done', style: Theme.of(context).textTheme.titleLarge),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.habit, required this.today, required this.onToggle});
  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDone = habit.done.contains(dayKey(today));
    final streak = currentStreak(habit.done, today);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(habit.emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(habit.name, style: Theme.of(context).textTheme.titleMedium),
                Text('🔥 $streak day streak · best ${bestStreak(habit.done)}', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5)),
              ]),
            ),
            IconButton.filled(
              key: Key('toggle-${habit.id}'),
              onPressed: onToggle,
              icon: Icon(isDone ? Icons.check : Icons.circle_outlined),
              style: IconButton.styleFrom(backgroundColor: isDone ? cs.primary : cs.surfaceContainerHighest, foregroundColor: isDone ? cs.onPrimary : cs.onSurface),
            ),
          ]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (var i = 6; i >= 0; i--) _Dot(on: habit.done.contains(dayKey(DateTime(today.year, today.month, today.day - i))), label: _wd(DateTime(today.year, today.month, today.day - i))),
          ]),
        ]),
      ),
    );
  }

  static String _wd(DateTime d) => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][d.weekday - 1];
}

class _Dot extends StatelessWidget {
  const _Dot({required this.on, required this.label});
  final bool on;
  final String label;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      Container(width: 28, height: 28, decoration: BoxDecoration(color: on ? cs.primary : cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(8))),
      const SizedBox(height: 4),
      Text(label, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
    ]);
  }
}
