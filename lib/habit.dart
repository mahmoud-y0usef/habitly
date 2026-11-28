import 'dart:convert';

class Habit {
  Habit({required this.id, required this.name, required this.emoji, Set<String>? done}) : done = done ?? {};
  final String id;
  String name;
  String emoji;
  final Set<String> done;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'emoji': emoji, 'done': done.toList()};
  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        id: j['id'] as String,
        name: j['name'] as String,
        emoji: j['emoji'] as String,
        done: Set<String>.from(j['done'] as List),
      );

  static String encodeAll(List<Habit> habits) => jsonEncode(habits.map((h) => h.toJson()).toList());
  static List<Habit> decodeAll(String s) =>
      (jsonDecode(s) as List).map((e) => Habit.fromJson(e as Map<String, dynamic>)).toList();
}
