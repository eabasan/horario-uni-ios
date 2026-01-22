import 'package:flutter/material.dart';

enum SubjectType { theory, practice }

class Subject {
  final String id;
  final String name;
  final SubjectType type;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int colorValue; // Storing color as int
  final int dayOfWeek; // 1 = Monday, 7 = Sunday
  final String? courseId;
  final String? epdNumber;

  Subject({
    required this.id,
    required this.name,
    required this.type,
    required this.startTime,
    required this.endTime,
    required this.colorValue,
    required this.dayOfWeek,
    this.courseId,
    this.epdNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.index,
      'startTimeHour': startTime.hour,
      'startTimeMinute': startTime.minute,
      'endTimeHour': endTime.hour,
      'endTimeMinute': endTime.minute,
      'colorValue': colorValue,
      'dayOfWeek': dayOfWeek,
      'courseId': courseId,
      'epdNumber': epdNumber,
    };
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'],
      name: json['name'],
      type: SubjectType.values[json['type']],
      startTime: TimeOfDay(hour: json['startTimeHour'], minute: json['startTimeMinute']),
      endTime: TimeOfDay(hour: json['endTimeHour'], minute: json['endTimeMinute']),
      colorValue: json['colorValue'],
      dayOfWeek: json['dayOfWeek'],
      courseId: json['courseId'],
      epdNumber: json['epdNumber'],
    );
  }

  Color get color => Color(colorValue);
}
