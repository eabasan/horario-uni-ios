import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/weekly_schedule.dart';
import '../models/subject.dart';
import '../models/task_exam.dart';
import '../models/course.dart';
import '../services/storage_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:googleapis/calendar/v3.dart' as gcal;

class ScheduleProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  final Uuid _uuid = const Uuid();

  List<WeeklySchedule> _schedules = [];
  List<TaskExam> _tasks = [];
  List<Course> _courses = [];
  String? _currentScheduleId;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: '298188276637-1mhhj0408co7vn8km657sm39aji7uvhd.apps.googleusercontent.com',
    scopes: [gcal.CalendarApi.calendarReadonlyScope],
  );
  bool _isGoogleSignedIn = false;
  final List<TaskExam> _googleEvents = [];

  List<WeeklySchedule> get schedules => _schedules;
  List<TaskExam> get tasks => _tasks;
  List<Course> get courses => _courses;
  bool get isGoogleSignedIn => _isGoogleSignedIn;
  List<TaskExam> get googleEvents => _googleEvents;
  
  WeeklySchedule? get currentSchedule {
    if (_currentScheduleId == null || _schedules.isEmpty) return null;
    try {
      return _schedules.firstWhere((s) => s.id == _currentScheduleId);
    } catch (e) {
      return null;
    }
  }

  Future<void> loadData() async {
    _schedules = await _storageService.getSchedules();
    _tasks = await _storageService.getTasks();
    _courses = await _storageService.getCourses();
    _currentScheduleId = await _storageService.getCurrentScheduleId();
    try {
      final account = await _googleSignIn.signInSilently();
      _isGoogleSignedIn = account != null;
      if (_isGoogleSignedIn) {
        final now = DateTime.now();
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 1, 1);
        await fetchGoogleCalendarEvents(start, end);
      }
    } catch (_) {}
    
    // Create a default schedule if none exists
    if (_schedules.isEmpty) {
      final defaultSchedule = WeeklySchedule(
        id: _uuid.v4(), 
        name: 'Horario Principal', 
        subjects: []
      );
      _schedules.add(defaultSchedule);
      _currentScheduleId = defaultSchedule.id;
      await _saveSchedules();
      await _storageService.saveCurrentScheduleId(_currentScheduleId!);
    } else {
      _currentScheduleId ??= _schedules.first.id;
    }

    notifyListeners();
  }

  // --- Course Management ---
  Future<void> addCourse(Course course) async {
    try {
      _courses.add(course);
      await _saveCourses();
      notifyListeners();
    } catch (e) {
      _courses.remove(course); // Rollback on error
      rethrow;
    }
  }

  Future<void> removeCourse(String id) async {
    _courses.removeWhere((c) => c.id == id);
    await _saveCourses();
    notifyListeners();
  }

  Future<void> updateCourse(Course updated) async {
    final index = _courses.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      _courses[index] = updated;
      await _saveCourses();
      notifyListeners();
    }
  }
  
  Course? getCourseById(String id) {
    try {
      return _courses.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // --- Schedule Management ---

  Future<void> addSchedule(String name) async {
    final newSchedule = WeeklySchedule(
      id: _uuid.v4(),
      name: name,
      subjects: [],
    );
    _schedules.add(newSchedule);
    await _saveSchedules();
    setCurrentSchedule(newSchedule.id);
  }

  Future<void> setCurrentSchedule(String id) async {
    _currentScheduleId = id;
    await _storageService.saveCurrentScheduleId(id);
    notifyListeners();
  }

  Future<void> deleteSchedule(String id) async {
    if (_schedules.length <= 1) return; // Don't delete the last schedule
    _schedules.removeWhere((s) => s.id == id);
    if (_currentScheduleId == id) {
      _currentScheduleId = _schedules.first.id;
      await _storageService.saveCurrentScheduleId(_currentScheduleId!);
    }
    await _saveSchedules();
    notifyListeners();
  }

  // --- Subject Management ---

  Future<void> addSubjectToCurrent(Subject subject) async {
    final schedule = currentSchedule;
    if (schedule != null) {
      schedule.subjects.add(subject);
      await _saveSchedules();
      notifyListeners();
    }
  }

  Future<void> removeSubjectFromCurrent(String subjectId) async {
    final schedule = currentSchedule;
    if (schedule != null) {
      schedule.subjects.removeWhere((s) => s.id == subjectId);
      await _saveSchedules();
      notifyListeners();
    }
  }

  Future<void> updateSubjectInCurrent(Subject updated) async {
    final schedule = currentSchedule;
    if (schedule != null) {
      final index = schedule.subjects.indexWhere((s) => s.id == updated.id);
      if (index != -1) {
        schedule.subjects[index] = updated;
        await _saveSchedules();
        notifyListeners();
      }
    }
  }

  Future<void> signInGoogle() async {
    final account = await _googleSignIn.signIn();
    _isGoogleSignedIn = account != null;
    if (_isGoogleSignedIn) {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, 1);
      final end = DateTime(now.year, now.month + 1, 1);
      await fetchGoogleCalendarEvents(start, end);
    }
    notifyListeners();
  }

  Future<void> signOutGoogle() async {
    await _googleSignIn.signOut();
    _isGoogleSignedIn = false;
    _googleEvents.clear();
    notifyListeners();
  }

  Future<void> fetchGoogleCalendarEvents(DateTime start, DateTime end) async {
    final account = await _googleSignIn.signInSilently();
    if (account == null) return;
    final headers = await account.authHeaders;
    final client = _GoogleAuthClient(headers);
    final api = gcal.CalendarApi(client);

    final calendars = await api.calendarList.list();
    _googleEvents.clear();

    for (final entry in calendars.items ?? []) {
      final calId = entry.id;
      if (calId == null) continue;
      final events = await api.events.list(
        calId,
        timeMin: start.toUtc(),
        timeMax: end.toUtc(),
        singleEvents: true,
        orderBy: 'startTime',
      );
      for (final e in events.items ?? []) {
        final startDt = e.start?.dateTime ?? e.start?.date;
        if (startDt == null) continue;
        final title = e.summary ?? '(Sin título)';
        _googleEvents.add(TaskExam(
          id: 'google_${e.id ?? title}_${startDt.millisecondsSinceEpoch}',
          title: title,
          description: e.description ?? '',
          dateTime: startDt.toLocal(),
          isExam: true,
          courseId: null,
        ));
      }
    }
    notifyListeners();
  }

  List<TaskExam> getCalendarEventsForDay(DateTime day) {
    final local = _tasks.where((t) => _sameDay(t.dateTime, day)).toList();
    final external = _googleEvents.where((t) => _sameDay(t.dateTime, day)).toList();
    return [...local, ...external];
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // --- Task/Exam Management ---

  Future<void> addTask(TaskExam task) async {
    _tasks.add(task);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> removeTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
      await _saveTasks();
      notifyListeners();
    }
  }

  // --- Helpers ---
  Future<void> _saveSchedules() async {
    await _storageService.saveSchedules(_schedules);
  }

  Future<void> _saveTasks() async {
    await _storageService.saveTasks(_tasks);
  }

  Future<void> _saveCourses() async {
    await _storageService.saveCourses(_courses);
  }
}

class _GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();
  _GoogleAuthClient(this._headers);
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}
