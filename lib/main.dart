import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:localstorage/localstorage.dart';
import 'service/schedule_service.dart';
import 'model/schedule.dart';
import 'ui/schedule_dialog.dart';
import 'ui/summary_page.dart';

const apiKey = 'AIzaSyAgGY_BiUc1YXi9QYlVjSQR78359_SMTGU';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initLocalStorage();
  await Gemini.init(apiKey: apiKey);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Schedule Summarizer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'My Schedules'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final ScheduleService _scheduleService = ScheduleService();
  List<Schedule> _schedules = [];

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  void _loadSchedules() {
    setState(() {
      _schedules = _scheduleService.getSchedules();
    });
  }

  Future<void> _addSchedule() async {
    final Schedule? newSchedule = await showDialog<Schedule>(
      context: context,
      builder: (context) => const ScheduleDialog(),
    );

    if (newSchedule != null) {
      await _scheduleService.saveSchedule(newSchedule);
      _loadSchedules();
    }
  }

  Future<void> _editSchedule(Schedule schedule) async {
    final Schedule? updatedSchedule = await showDialog<Schedule>(
      context: context,
      builder: (context) => ScheduleDialog(schedule: schedule),
    );

    if (updatedSchedule != null) {
      await _scheduleService.saveSchedule(updatedSchedule);
      _loadSchedules();
    }
  }

  Future<void> _deleteSchedule(String id) async {
    await _scheduleService.deleteSchedule(id);
    _loadSchedules();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.summarize),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SummaryPage(schedules: _schedules),
                ),
              );
            },
            tooltip: 'Summary',
          ),
        ],
      ),
      body: _schedules.isEmpty
          ? const Center(child: Text('No schedules yet'))
          : ListView.builder(
              itemCount: _schedules.length,
              itemBuilder: (context, index) {
                final schedule = _schedules[index];
                return ListTile(
                  title: Text(schedule.title),
                  subtitle: Text(
                    '${schedule.time.format(context)} - ${schedule.description}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _editSchedule(schedule),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteSchedule(schedule.id),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addSchedule,
        tooltip: 'Add Schedule',
        child: const Icon(Icons.add),
      ),
    );
  }
}
