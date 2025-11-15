// lib/models/activity.dart
class Activity {
  final int? id;
  final String type;
  final int duration;
  final int calories;
  final DateTime date;
  final String? notes;

  Activity({
    this.id,
    required this.type,
    required this.duration,
    required this.calories,
    required this.date,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'duration': duration,
      'calories': calories,
      'date': date.toIso8601String(),   // Store as String
      'notes': notes,
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'],
      type: map['type'],
      duration: map['duration'],
      calories: map['calories'],
      date: DateTime.parse(map['date']), // Convert BACK to DateTime
      notes: map['notes'],
    );
  }
}
