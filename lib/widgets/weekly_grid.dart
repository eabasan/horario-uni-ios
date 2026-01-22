import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/subject.dart';
import '../providers/schedule_provider.dart';

class WeeklyGrid extends StatelessWidget {
  final int startHour = 14;
  final int endHour = 22;

  const WeeklyGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final schedule = Provider.of<ScheduleProvider>(context).currentSchedule;

    if (schedule == null) {
      return const Center(child: Text("No hay horario seleccionado"));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Time Column
              _buildTimeColumn(context),
              
              // Days Columns
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: constraints.maxWidth > 600 ? constraints.maxWidth - 50 : 600, // Min width for scroll
                    child: Row(
                      children: List.generate(4, (index) {
                        return Expanded(
                          child: _buildDayColumn(context, index + 1, schedule.subjects),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  double _hourHeight(BuildContext context) {
    final totalHours = endHour - startHour + 1;
    final media = MediaQuery.of(context);
    final available = media.size.height - media.padding.top - media.padding.bottom - 30;
    return available / totalHours;
  }

  Widget _buildTimeColumn(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 30), // Header space
        ...List.generate(endHour - startHour + 1, (index) {
          return SizedBox(
            height: _hourHeight(context),
            width: 50,
            child: Center(
              child: Text(
                "${startHour + index}:00",
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDayColumn(BuildContext context, int day, List<Subject> subjects) {
    final rangeStart = startHour * 60;
    final rangeEnd = endHour * 60;
    final daySubjects = subjects.where((s) {
      if (s.dayOfWeek != day) return false;
      final sStart = s.startTime.hour * 60 + s.startTime.minute;
      final sEnd = s.endTime.hour * 60 + s.endTime.minute;
      return sEnd > rangeStart && sStart < rangeEnd;
    }).toList();
    final dayNames = ["Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom"];

    // 1. Calculate layout for overlapping events
    daySubjects.sort((a, b) {
      final aStart = a.startTime.hour * 60 + a.startTime.minute;
      final bStart = b.startTime.hour * 60 + b.startTime.minute;
      return aStart.compareTo(bStart);
    });

    // Helper to get start/end in minutes from 00:00
    int getStart(Subject s) => s.startTime.hour * 60 + s.startTime.minute;
    int getEnd(Subject s) => s.endTime.hour * 60 + s.endTime.minute;

    List<List<Subject>> clusters = [];
    if (daySubjects.isNotEmpty) {
      List<Subject> currentCluster = [daySubjects[0]];
      int clusterEnd = getEnd(daySubjects[0]);

      for (int i = 1; i < daySubjects.length; i++) {
        final s = daySubjects[i];
        if (getStart(s) < clusterEnd) {
          currentCluster.add(s);
          clusterEnd = getEnd(s) > clusterEnd ? getEnd(s) : clusterEnd;
        } else {
          clusters.add(currentCluster);
          currentCluster = [s];
          clusterEnd = getEnd(s);
        }
      }
      clusters.add(currentCluster);
    }

    // Assign visual properties (colIndex, totalCols) to each subject
    Map<String, _LayoutData> layoutMap = {};
    
    for (var cluster in clusters) {
      List<List<Subject>> columns = [];
      for (var s in cluster) {
        bool placed = false;
        for (int i = 0; i < columns.length; i++) {
          final lastInCol = columns[i].last;
          if (getStart(s) >= getEnd(lastInCol)) {
            columns[i].add(s);
            layoutMap[s.id] = _LayoutData(colIndex: i);
            placed = true;
            break;
          }
        }
        if (!placed) {
          columns.add([s]);
          layoutMap[s.id] = _LayoutData(colIndex: columns.length - 1);
        }
      }
      // Update totalCols for all in this cluster
      for (var s in cluster) {
        layoutMap[s.id]!.totalCols = columns.length;
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            // Header
            Container(
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                color: Colors.grey.shade50,
              ),
              child: Text(
                dayNames[day - 1],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            
            // Grid
            SizedBox(
              height: (endHour - startHour + 1) * _hourHeight(context),
              child: Stack(
                children: [
                  // Horizontal Lines
                  ...List.generate(endHour - startHour + 1, (index) {
                    return Positioned(
                      top: index * _hourHeight(context),
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 1,
                        color: Colors.grey.shade200,
                      ),
                    );
                  }),

                  // Subjects
                  ...daySubjects.map((subject) {
                    final layout = layoutMap[subject.id] ?? _LayoutData(colIndex: 0, totalCols: 1);
                    return _buildSubjectBlock(context, subject, layout, constraints.maxWidth);
                  }),
                ],
              ),
            ),
          ],
        );
      }
    );
  }

  Widget _buildSubjectBlock(BuildContext context, Subject subject, _LayoutData layout, double colWidth) {
    final int subjStartMin = subject.startTime.hour * 60 + subject.startTime.minute;
    final int subjEndMin = subject.endTime.hour * 60 + subject.endTime.minute;
    final int rangeStartMin = startHour * 60;
    final int rangeEndMin = endHour * 60;

    final int displayStartMin = subjStartMin < rangeStartMin ? rangeStartMin : subjStartMin;
    final int displayEndMin = subjEndMin > rangeEndMin ? rangeEndMin : subjEndMin;

    if (displayEndMin <= displayStartMin) {
      return const SizedBox.shrink();
    }

    final double start = ((displayStartMin - rangeStartMin) / 60) * _hourHeight(context);
    final double duration = ((displayEndMin - displayStartMin) / 60) * _hourHeight(context);

    final double width = (colWidth / layout.totalCols);
    final double left = layout.colIndex * width;

    return Positioned(
      top: start,
      left: left,
      width: width,
      height: duration,
      child: GestureDetector(
        onLongPress: () {
          // Confirm delete
           showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Eliminar asignatura'),
              content: Text('¿Seguro que quieres eliminar ${subject.name}?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () {
                    Provider.of<ScheduleProvider>(context, listen: false)
                        .removeSubjectFromCurrent(subject.id);
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Eliminar'),
                ),
              ],
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.all(1), // Small gap between blocks
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: subject.color,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(2, 2),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(), // Disable user scrolling, just for overflow handling
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      subject.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 11, 
                        color: Colors.black87
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    if (subject.epdNumber != null)
                      Text(
                        "EPD ${subject.epdNumber}",
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    Text(
                      "${subject.startTime.format(context)} - ${subject.endTime.format(context)}",
                      style: const TextStyle(fontSize: 9, color: Colors.black54),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Text(
                      subject.type == SubjectType.theory ? "EB" : "EPD",
                       style: const TextStyle(fontSize: 9, fontStyle: FontStyle.italic),
                       overflow: TextOverflow.ellipsis,
                       maxLines: 1,
                    ),
                  ],
                ),
              );
            }
          ),
        ),
      ),
    );
  }
}

class _LayoutData {
  int colIndex;
  int totalCols;
  _LayoutData({required this.colIndex, this.totalCols = 1});
}
