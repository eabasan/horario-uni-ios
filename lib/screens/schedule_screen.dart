import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/weekly_grid.dart';
import 'add_subject_screen.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildScheduleSelector(context),
          const Expanded(child: WeeklyGrid()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddSubjectScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildScheduleSelector(BuildContext context) {
    return Consumer<ScheduleProvider>(
      builder: (context, provider, _) {
        if (provider.schedules.isEmpty) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.blue.shade50,
          child: Row(
            children: [
              const Text("Horario: ", style: TextStyle(fontWeight: FontWeight.bold)),
              Expanded(
                child: DropdownButton<String>(
                  value: provider.currentSchedule?.id,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: provider.schedules.map((s) {
                    return DropdownMenuItem(
                      value: s.id,
                      child: Text(s.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      provider.setCurrentSchedule(value);
                    }
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _showAddScheduleDialog(context),
              ),
               if (provider.schedules.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                     if (provider.currentSchedule != null) {
                        provider.deleteSchedule(provider.currentSchedule!.id);
                     }
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showAddScheduleDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Horario'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nombre del horario'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Provider.of<ScheduleProvider>(context, listen: false)
                    .addSchedule(controller.text);
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }
}
