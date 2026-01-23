import 'package:flutter/material.dart';

class Course {
  final String id;
  final String name;
  final int colorValue;
  final String notes;

  Course({
    required this.id,
    required this.name,
    required this.colorValue,
    this.notes = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'colorValue': colorValue,
      'notes': notes,
    };
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      name: json['name'],
      colorValue: json['colorValue'],
      notes: json['notes'] ?? '',
    );
  }

  Color get color => Color(colorValue);
}
