// Model representing a single habit
class Habit {
  final String id;
  String name;
  bool isCompleted;
  final DateTime createdAt;

  Habit({
    required this.id,
    required this.name,
    this.isCompleted = false,
    required this.createdAt,
  });

  // Serialize to JSON string for SharedPreferences storage
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
      };

  // Deserialize from JSON map loaded from SharedPreferences
  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'],
        name: json['name'],
        isCompleted: json['isCompleted'] ?? false,
        createdAt: DateTime.parse(json['createdAt']),
      );
}
