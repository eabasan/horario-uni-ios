class TaskExam {
  final String id;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool isExam; // true for Exam, false for Task
  bool isCompleted;
  final String? courseId;

  TaskExam({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.isExam,
    this.isCompleted = false,
    this.courseId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'isExam': isExam,
      'isCompleted': isCompleted,
      'courseId': courseId,
    };
  }

  factory TaskExam.fromJson(Map<String, dynamic> json) {
    return TaskExam(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      dateTime: DateTime.parse(json['dateTime']),
      isExam: json['isExam'],
      isCompleted: json['isCompleted'] ?? false,
      courseId: json['courseId'],
    );
  }
}
