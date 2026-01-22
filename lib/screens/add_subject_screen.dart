import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/subject.dart';
import '../providers/schedule_provider.dart';
import '../utils/app_colors.dart';

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _epdController = TextEditingController();
  SubjectType _selectedType = SubjectType.theory;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 30);
  int _selectedDay = 1;
  int _selectedColorIndex = 0;
  String? _selectedCourseId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Añadir Asignatura')),
      body: Consumer<ScheduleProvider>(
        builder: (context, provider, child) {
          final courses = provider.courses;
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (courses.isNotEmpty) ...[
                     DropdownButtonFormField<String>(
                      initialValue: _selectedCourseId,
                      decoration: const InputDecoration(labelText: 'Asignatura'),
                      hint: const Text("Selecciona una asignatura"),
                      items: courses.map((c) {
                        return DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedCourseId = val;
                          if (val != null) {
                            final course = provider.getCourseById(val);
                            if (course != null) {
                              _nameController.text = course.name;
                              // Find color index
                              final idx = AppColors.allPastels.indexWhere(
                                (c) => c.toARGB32() == course.colorValue
                              );
                              if (idx != -1) _selectedColorIndex = idx;
                            }
                          }
                        });
                      },
                      validator: (value) {
                         if (courses.isNotEmpty && _nameController.text.isEmpty && value == null) {
                           return 'Selecciona una asignatura o escribe un nombre';
                         }
                         return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nombre (o crear nueva)'),
                    enabled: _selectedCourseId == null, // Disable if course selected? Or allow override? Better disable or make readonly
                     validator: (value) =>
                        value == null || value.isEmpty ? 'Introduce un nombre' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  DropdownButtonFormField<SubjectType>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(labelText: 'Tipo'),
                    items: SubjectType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type == SubjectType.theory ? 'EB - Teoría' : 'EPD - Práctica'),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedType = val!),
                  ),
                  const SizedBox(height: 16),

                  if (_selectedType == SubjectType.practice) ...[
                    TextFormField(
                      controller: _epdController,
                      decoration: const InputDecoration(labelText: 'Número de EPD/Grupo (Ej. 2, 1A)'),
                    ),
                    const SizedBox(height: 16),
                  ],

                  DropdownButtonFormField<int>(
                    initialValue: _selectedDay,
                    decoration: const InputDecoration(labelText: 'Día'),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Lunes')),
                      DropdownMenuItem(value: 2, child: Text('Martes')),
                      DropdownMenuItem(value: 3, child: Text('Miércoles')),
                      DropdownMenuItem(value: 4, child: Text('Jueves')),
                      DropdownMenuItem(value: 5, child: Text('Viernes')),
                      DropdownMenuItem(value: 6, child: Text('Sábado')),
                      DropdownMenuItem(value: 7, child: Text('Domingo')),
                    ],
                    onChanged: (val) => setState(() => _selectedDay = val!),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          title: const Text('Inicio'),
                          subtitle: Text(_startTime.format(context)),
                          onTap: () async {
                            final t = await showTimePicker(
                                context: context, initialTime: _startTime);
                            if (t != null) setState(() => _startTime = t);
                          },
                        ),
                      ),
                      Expanded(
                        child: ListTile(
                          title: const Text('Fin'),
                          subtitle: Text(_endTime.format(context)),
                          onTap: () async {
                            final t = await showTimePicker(
                                context: context, initialTime: _endTime);
                            if (t != null) setState(() => _endTime = t);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  const Text('Color:', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppColors.allPastels.length,
                      itemBuilder: (context, index) {
                        final color = AppColors.allPastels[index];
                        return GestureDetector(
                          onTap: _selectedCourseId != null 
                              ? null // Disable color picking if course selected
                              : () => setState(() => _selectedColorIndex = index),
                          child: Opacity(
                            opacity: _selectedCourseId != null && _selectedColorIndex != index ? 0.3 : 1.0,
                            child: Container(
                              width: 40,
                              height: 40,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: _selectedColorIndex == index
                                    ? Border.all(color: Colors.black, width: 2)
                                    : null,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _saveSubject(provider),
                      child: const Text('Guardar'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  void _saveSubject(ScheduleProvider provider) {
    if (_formKey.currentState!.validate()) {
      // If user typed a name but didn't select a course, should we create a course?
      // Requirement says "Catálogo... guardar una sola vez".
      // I'll just create the subject with null courseId if not selected.
      
      final subject = Subject(
        id: const Uuid().v4(),
        name: _nameController.text,
        type: _selectedType,
        startTime: _startTime,
        endTime: _endTime,
        colorValue: AppColors.allPastels[_selectedColorIndex].toARGB32(),
        dayOfWeek: _selectedDay,
        courseId: _selectedCourseId,
        epdNumber: _selectedType == SubjectType.practice && _epdController.text.isNotEmpty 
            ? _epdController.text 
            : null,
      );

      provider.addSubjectToCurrent(subject);

      Navigator.of(context).pop();
    }
  }
}
