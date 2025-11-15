// lib/model/activity_model.dart
class Activity {
  String name;
  String category;
  int durationHours;
  bool isDone;
  String? note;

  Activity({
    required this.name,
    required this.category,
    required this.durationHours,
    required this.isDone,
    this.note,
  });

  @override
  String toString() {
    return 'Activity(name: $name, category: $category, duration: $durationHours, isDone: $isDone, note: $note)';
  }
}
