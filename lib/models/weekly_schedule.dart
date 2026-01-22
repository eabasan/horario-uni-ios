import 'subject.dart';

class WeeklySchedule {
  final String id;
  String name;
  List<Subject> subjects;

  WeeklySchedule({
    required this.id,
    required this.name,
    required this.subjects,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'subjects': subjects.map((s) => s.toJson()).toList(),
    };
  }

  factory WeeklySchedule.fromJson(Map<String, dynamic> json) {
    var list = json['subjects'] as List;
    List<Subject> subjectsList = list.map((i) => Subject.fromJson(i)).toList();

    return WeeklySchedule(
      id: json['id'],
      name: json['name'],
      subjects: subjectsList,
    );
  }
}
