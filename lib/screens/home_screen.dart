import 'package:flutter/material.dart';
import 'schedule_screen.dart';
import 'tasks_screen.dart';
import 'courses_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  
  static final List<Widget> _pages = <Widget>[
    const ScheduleScreen(),
    const TasksScreen(),
    const CoursesScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_view_week),
            label: 'Horario',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task),
            label: 'Tareas/Exámenes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Mis Asignaturas',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemTapped,
      ),
    );
  }
}
