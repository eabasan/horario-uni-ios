import 'package:flutter/material.dart';

class Course {
  final String id;
  final String name;
  final int colorValue;

  Course({
    required this.id,
    required this.name,
    required this.colorValue,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'colorValue': colorValue,
    };
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      name: json['name'],
      colorValue: json['colorValue'],
    );
  }

  Color get color => Color(colorValue);
}
