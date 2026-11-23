
import 'package:flutter/material.dart';

void main() {
  runApp(const DailyMateApp());
}

class DailyMateApp extends StatelessWidget {
  const DailyMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DailyMate',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
 
final List<String> tasks = [
  'Learn Flutter basics',
  'Build my first UI',
  'Understand Docker',
];

List<bool> isCompleted = [false, false, false];

int get completedTasks {
  return isCompleted.where((completed) => completed).length;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DailyMate'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Good day! 👋',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Let’s make today productive.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Tasks Completed',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$completedTasks / ${tasks.length}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'My Tasks',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

...tasks.asMap().entries.map((entry) {
  int index = entry.key;
  String task = entry.value;

  return Card(
    child: CheckboxListTile(
      title: Text(
        task,
        style: TextStyle(
          decoration: isCompleted[index]
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),
      value: isCompleted[index],
      onChanged: (value) {
        setState(() {
          isCompleted[index] = value!;
        });
      },
    ),
  );
}),


            const Spacer(),

            Center(
  child: Text(
    completedTasks == tasks.length
        ? 'All tasks completed! 🎉'
        : 'Keep going!',
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  ),
),
          ],
        ),
      ),
    );
  }
}
