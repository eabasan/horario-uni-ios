import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/task_exam.dart';
import '../providers/schedule_provider.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  bool _isCalendarView = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exámenes y Tareas'),
        actions: [
          Consumer<ScheduleProvider>(
            builder: (context, provider, _) {
              return IconButton(
                tooltip: provider.isGoogleSignedIn ? 'Actualizar Google Calendar' : 'Iniciar sesión con Google',
                icon: Icon(provider.isGoogleSignedIn ? Icons.cloud_done : Icons.cloud),
                onPressed: () async {
                  if (!provider.isGoogleSignedIn) {
                    await provider.signInGoogle();
                  } else {
                    final now = DateTime.now();
                    await provider.fetchGoogleCalendarEvents(
                      DateTime(now.year, now.month, 1),
                      DateTime(now.year, now.month + 1, 1),
                    );
                  }
                },
              );
            },
          ),
          IconButton(
            icon: Icon(_isCalendarView ? Icons.list : Icons.calendar_month),
            onPressed: () {
              setState(() {
                _isCalendarView = !_isCalendarView;
              });
            },
          )
        ],
      ),
      body: Consumer<ScheduleProvider>(
        builder: (context, provider, _) {
          return _isCalendarView
              ? _buildCalendarView(provider)
              : _buildListView(provider);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        child: const Icon(Icons.add_task),
      ),
    );
  }

  Widget _buildListView(ScheduleProvider provider) {
    final tasks = List<TaskExam>.from(provider.tasks)
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    if (tasks.isEmpty) {
      return const Center(child: Text("No hay tareas pendientes"));
    }

    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return _buildTaskTile(context, provider, task);
      },
    );
  }

  Widget _buildTaskTile(BuildContext context, ScheduleProvider provider, TaskExam task) {
    final course = task.courseId != null ? provider.getCourseById(task.courseId!) : null;
    final color = course?.color ?? (task.isExam ? Colors.redAccent : Colors.blueAccent);

    return Dismissible(
      key: Key(task.id),
      background: Container(color: Colors.red),
      onDismissed: (_) {
        provider.removeTask(task.id);
      },
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(
            task.isExam ? Icons.school : Icons.assignment,
            color: color,
            size: 20,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (course != null)
              Text(course.name, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
            Text(
              "${DateFormat.yMMMd('es_ES').format(task.dateTime)} - ${task.description}",
            ),
          ],
        ),
        trailing: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => provider.toggleTaskCompletion(task.id),
        ),
      ),
    );
  }

  Widget _buildCalendarView(ScheduleProvider provider) {
    return Column(
      children: [
        TableCalendar<TaskExam>(
          locale: 'es_ES',
          firstDay: DateTime.utc(2020, 10, 16),
          lastDay: DateTime.utc(2030, 3, 14),
          focusedDay: _focusedDay,
          calendarFormat: _calendarFormat,
          rowHeight: 85, // Increased height for event banners
          availableCalendarFormats: const {
             CalendarFormat.month: 'Mes',
             CalendarFormat.twoWeeks: '2 Semanas',
             CalendarFormat.week: 'Semana',
          },
          selectedDayPredicate: (day) {
            return isSameDay(_selectedDay, day);
          },
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          },
          onFormatChanged: (format) {
             if (_calendarFormat != format) {
                setState(() {
                  _calendarFormat = format;
                });
              }
          },
          onPageChanged: (focusedDay) {
            _focusedDay = focusedDay;
          },
          eventLoader: (day) {
            return provider.getCalendarEventsForDay(day);
          },
          calendarStyle: CalendarStyle(
            outsideDaysVisible: true,
            cellAlignment: Alignment.topCenter,
            markersAlignment: Alignment.bottomCenter,
            todayDecoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.blue, width: 1.5),
              color: Colors.transparent,
            ),
            todayTextStyle: const TextStyle(color: Colors.black),
          ),
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, day, events) => _buildEventsMarker(context, day, events, provider),
          ),
        ),
        const SizedBox(height: 8.0),
        Expanded(
          child: _buildEventList(provider),
        ),
      ],
    );
  }

  Widget _buildEventsMarker(BuildContext context, DateTime day, List<TaskExam> events, ScheduleProvider provider) {
    if (events.isEmpty) return const SizedBox();

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ...events.take(2).map((event) {
             final course = event.courseId != null ? provider.getCourseById(event.courseId!) : null;
             final color = course?.color ?? (event.isExam ? Colors.redAccent : Colors.blueAccent);
             
             return Container(
               margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
               padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
               width: double.infinity,
               decoration: BoxDecoration(
                 color: color.withValues(alpha: 0.3),
                 borderRadius: BorderRadius.circular(4),
                 border: Border.all(color: color.withValues(alpha: 0.5), width: 0.5),
               ),
               child: Text(
                 event.title,
                 style: const TextStyle(fontSize: 9, color: Colors.black87, fontWeight: FontWeight.w600),
                 overflow: TextOverflow.ellipsis,
                 maxLines: 1,
                 textAlign: TextAlign.center,
               ),
             );
          }),
          if (events.length > 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                '+${events.length - 2}',
                style: TextStyle(fontSize: 9, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
              ),
            ),
      ],
    );
  }

  Widget _buildEventList(ScheduleProvider provider) {
    final selectedEvents = provider.getCalendarEventsForDay(_selectedDay ?? _focusedDay);

    return ListView.builder(
      itemCount: selectedEvents.length,
      itemBuilder: (context, index) {
        final task = selectedEvents[index];
        return _buildTaskTile(context, provider, task);
      },
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    bool isExam = false;
    String? selectedCourseId;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final provider = Provider.of<ScheduleProvider>(context, listen: false);
          // We need to access provider data, but we are in a static context mostly.
          // Better use Consumer inside content or just grab lists.
          final courses = provider.courses;

          return AlertDialog(
            title: const Text('Nueva Tarea/Examen'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (courses.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: selectedCourseId,
                      decoration: const InputDecoration(labelText: 'Asignatura (Opcional)'),
                      items: courses.map((c) {
                        return DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => selectedCourseId = val),
                    ),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Título'),
                  ),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text("Fecha: "),
                      TextButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (d != null) {
                            setState(() => selectedDate = d);
                          }
                        },
                        child: Text(DateFormat.yMMMd('es_ES').format(selectedDate)),
                      )
                    ],
                  ),
                  CheckboxListTile(
                    title: const Text("Es un Examen"),
                    value: isExam,
                    onChanged: (val) => setState(() => isExam = val!),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty) {
                    final task = TaskExam(
                      id: const Uuid().v4(),
                      title: titleController.text,
                      description: descController.text,
                      dateTime: selectedDate,
                      isExam: isExam,
                      courseId: selectedCourseId,
                    );
                    Provider.of<ScheduleProvider>(context, listen: false)
                        .addTask(task);
                    Navigator.of(ctx).pop();
                  }
                },
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      ),
    );
  }
}
