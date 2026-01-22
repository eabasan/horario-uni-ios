import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weekly_schedule.dart';
import '../models/task_exam.dart';
import '../models/course.dart';

class StorageService {
  static const String _schedulesKey = 'schedules_data';
  static const String _tasksKey = 'tasks_data';
  static const String _currentScheduleIdKey = 'current_schedule_id';
  static const String _coursesKey = 'courses_data';

  Future<void> saveSchedules(List<WeeklySchedule> schedules) async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(schedules.map((s) => s.toJson()).toList());
    await prefs.setString(_schedulesKey, data);
  }

  Future<List<WeeklySchedule>> getSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_schedulesKey);
    if (data == null) return [];
    
    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((json) => WeeklySchedule.fromJson(json)).toList();
  }

  Future<void> saveTasks(List<TaskExam> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_tasksKey, data);
  }

  Future<List<TaskExam>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_tasksKey);
    if (data == null) return [];

    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((json) => TaskExam.fromJson(json)).toList();
  }

  Future<void> saveCourses(List<Course> courses) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String data = jsonEncode(courses.map((c) => c.toJson()).toList());
      await prefs.setString(_coursesKey, data);
    } catch (e) {
      debugPrint('Error saving courses: $e');
      rethrow;
    }
  }

  Future<List<Course>> getCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_coursesKey);
    if (data == null) return [];

    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((json) => Course.fromJson(json)).toList();
  }

  Future<void> saveCurrentScheduleId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentScheduleIdKey, id);
  }

  Future<String?> getCurrentScheduleId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentScheduleIdKey);
  }
}
