import 'dart:math';
import 'package:flutter/material.dart';
import 'services/task_api.dart';
void main() {
  runApp(const DailyMateApp());
}

// --------------------------------------------------
// APP
// --------------------------------------------------

class DailyMateApp extends StatelessWidget {
  const DailyMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DailyMate',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF09090F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9B5CFF),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// --------------------------------------------------
// HOME SCREEN
// --------------------------------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final Random random = Random();

  final TextEditingController taskController =
      TextEditingController();

 // Tasks received from Spring Boot API
List<Map<String, dynamic>> taskItems = [];

bool isLoading = true;
String? errorMessage;

// Keep existing UI compatible
List<String> get tasks =>
    taskItems.map((task) => task['title'] as String).toList();

List<bool> get isCompleted =>
    taskItems.map((task) => task['completed'] as bool).toList();
 
  final List<String> funnyDialogues = [
    'Mogambo khush hua! 😎',
    'Picture abhi baaki hai, mere dost! 🎬',
    'All is well... task bhi done! 😂',
    'Babu bhaiya, task complete ho gaya! 🤌',
    'Ek baar jo maine task complete kar diya... 💀',
    'Ye toh shuru hote hi khatam ho gaya! 🔥',
    'Main apni favourite productivity hoon! ✨',
    'POV: procrastination got defeated 🫡',
    'Productivity unlocked. Ab chai milegi? ☕',
    'Aaj toh system hang kar diya! 💅',
    'Main character energy: 100% 💜',
    'Task completed. Tension not found. 😌',
    'Arre wah! Kya baat hai! 👏',
    'Task gaya, sukoon aaya! 🧘',
    'Thanos bhi itna productive nahi tha! 💥',
    'Ye dil maange more tasks! 🚀',
  ];

  String currentDialogue =
      'Aaj ka scene: thoda kaam, thoda aaram 😎';

  String? lastDialogue;

  bool showBoom = false;

  late final AnimationController boomController;

  final List<BurstParticle> particles = [];

  int get completedTasks {
    return isCompleted.where((done) => done).length;
  }

  double get progress {
    if (tasks.isEmpty) return 0;
    return completedTasks / tasks.length;
  }

  Future<void> loadTasks() async {
  try {
    final data = await TaskApi.getTasks();

    if (!mounted) return;

    setState(() {
      taskItems = data
          .map((task) => Map<String, dynamic>.from(task))
          .toList();

      errorMessage = null;
    });
  } catch (e) {
    if (!mounted) return;

    setState(() {
      errorMessage = 'Unable to load tasks. Please try again.';
    });
  } finally {
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }
}

  @override
  void initState() {
    super.initState();
    loadTasks();

    // Prepare particles for the celebration animation.
    for (int i = 0; i < 75; i++) {
      particles.add(
        BurstParticle(
          angle: random.nextDouble() * pi * 2,
          speed: 80 + random.nextDouble() * 260,
          radius: 3 + random.nextDouble() * 5,
          color: [
            const Color(0xFF9B5CFF),
            const Color(0xFF00E5FF),
            const Color(0xFFFF4FD8),
            const Color(0xFFFFD166),
            const Color(0xFF7CFFB2),
          ][random.nextInt(5)],
        ),
      );
    }

    boomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    boomController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    boomController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          showBoom = false;
        });
      }
    });
  }

  @override
  void dispose() {
    taskController.dispose();
    boomController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // ADD TASK
  // --------------------------------------------------

  
Future<void> addTask() async {
  final String title = taskController.text.trim();

  if (title.isEmpty) return;

  try {
    final newTask = await TaskApi.addTask(title);

    if (!mounted) return;

    setState(() {
      taskItems.add(newTask);
    });

    taskController.clear();
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not add task. Please try again!'),
      ),
    );
  }
}


  // --------------------------------------------------
  // COMPLETE TASK
  // --------------------------------------------------

  
Future<void> toggleTask(int index, bool value) async {
  final task = taskItems[index];
  final int id = task['id'] as int;

  if (!value) {
    return;
  }

  try {
    await TaskApi.completeTask(id);

    if (!mounted) return;

    setState(() {
      taskItems[index]['completed'] = true;
      taskItems[index]['completedAt'] =
          DateTime.now().toIso8601String();
    });

    celebrateTask();
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not complete task. Please try again!'),
      ),
    );
  }
}

  // --------------------------------------------------
  // DELETE TASK
  // --------------------------------------------------

  
Future<void> deleteTask(int index) async {
  final int id = taskItems[index]['id'] as int;

  try {
    await TaskApi.deleteTask(id);

    if (!mounted) return;

    setState(() {
      taskItems.removeAt(index);
    });
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not delete task. Please try again!'),
      ),
    );
  }
}

  // --------------------------------------------------
  // RANDOM DIALOGUE + BOOM
  // --------------------------------------------------

  void celebrateTask() {
    String newDialogue;

    do {
      newDialogue =
          funnyDialogues[random.nextInt(funnyDialogues.length)];
    } while (newDialogue == lastDialogue);

    setState(() {
      lastDialogue = newDialogue;
      currentDialogue = newDialogue;
      showBoom = true;
    });

    boomController.forward(from: 0);
  }

  // --------------------------------------------------
  // UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Main scrollable screen
            ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Hey, legend! ✨',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF3F0FF),
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Aaj ka kaam, aaj hi... theoretically.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF9994AA),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      '🦥',
                      style: TextStyle(fontSize: 40),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Progress card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF21103D),
                        Color(0xFF102A3A),
                        Color(0xFF28152F),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF9B5CFF)
                          .withOpacity(0.35),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF9B5CFF)
                            .withOpacity(0.20),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "TODAY'S VIBE",
                        style: TextStyle(
                          color: Color(0xFFB9A4E9),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.4,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$completedTasks',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: 8,
                              left: 5,
                            ),
                            child: Text(
                              '/ ${tasks.length} tasks done',
                              style: const TextStyle(
                                color: Color(0xFFBDB6D1),
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor:
                              Colors.white.withOpacity(0.10),
                          valueColor:
                              const AlwaysStoppedAnimation(
                            Color(0xFF00E5FF),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        progress == 1
                            ? 'Absolute legend! 🏆'
                            : 'Small steps, big main-character energy.',
                        style: const TextStyle(
                          color: Color(0xFFE0D9F3),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Add task field
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF171720),
                          borderRadius:
                              BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF343044),
                          ),
                        ),
                        child: TextField(
                          controller: taskController,
                          onSubmitted: (_) => addTask(),
                          style: const TextStyle(
                            color: Color(0xFFF3F0FF),
                            fontSize: 14,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Add a task, bestie...',
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF777386),
                            ),
                            prefixIcon: Icon(
                              Icons.edit_note_rounded,
                              color: Color(0xFF00E5FF),
                            ),
                            border: InputBorder.none,
                            contentPadding:
                                EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    SizedBox(
                      height: 54,
                      width: 54,
                      child: ElevatedButton(
                        onPressed: addTask,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFF9B5CFF),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                          ),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 28,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                // Task heading
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'My Tasks 🎯',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF3F0FF),
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF281644),
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${tasks.length} tasks',
                        style: const TextStyle(
                          color: Color(0xFFCBADFF),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Empty state
                if (tasks.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF171720),
                      borderRadius:
                          BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF292936),
                      ),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          '🫠',
                          style: TextStyle(fontSize: 36),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'No tasks. No drama.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Add something before the day disappears!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF9994AA),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Task list
                ...List.generate(
                  tasks.length,
                  (index) => TaskTile(
                    task: tasks[index],
                    completed: isCompleted[index],
                    onToggle: (value) {
                      toggleTask(index, value);
                    },
                    onDelete: () {
                      deleteTask(index);
                    },
                  ),
                ),

                const SizedBox(height: 18),

                // Random dialogue
                AnimatedSwitcher(
                  duration: const Duration(
                    milliseconds: 350,
                  ),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: animation,
                        child: child,
                      ),
                    );
                  },
                  child: Text(
                    currentDialogue,
                    key: ValueKey(currentDialogue),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00E5FF),
                    ),
                  ),
                ),

                const SizedBox(height: 18),
              ],
            ),

            // BOOM celebration overlay
            if (showBoom)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: boomController,
                    builder: (context, child) {
                      double value = boomController.value;

                      double scale = value < 0.35
                          ? 0.4 + value * 2.2
                          : 1.17 - (value - 0.35) * 0.25;

                      double opacity =
                          (1 - value).clamp(0.0, 1.0);

                      return Stack(
                        children: [
                          // Colorful particle explosion
                          Positioned.fill(
                            child: CustomPaint(
                              painter: BurstPainter(
                                progress: value,
                                particles: particles,
                              ),
                            ),
                          ),

                          // BOOM text
                          Center(
                            child: Opacity(
                              opacity: opacity,
                              child: Transform.scale(
                                scale: scale,
                                child: Container(
                                  padding:
                                      const EdgeInsets
                                          .symmetric(
                                    horizontal: 28,
                                    vertical: 18,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient:
                                        const LinearGradient(
                                      colors: [
                                        Color(0xFF9B5CFF),
                                        Color(0xFFFF4FD8),
                                      ],
                                    ),
                                    borderRadius:
                                        BorderRadius
                                            .circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF9B5CFF,
                                        ).withOpacity(0.55),
                                        blurRadius: 35,
                                        spreadRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    'BOOM! 💥',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 32,
                                      fontWeight:
                                          FontWeight.w900,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// TASK TILE WITH HOVER ANIMATION
// --------------------------------------------------

class TaskTile extends StatefulWidget {
  final String task;
  final bool completed;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.completed,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          isHovered = false;
        });
      },
      child: AnimatedScale(
        scale: isHovered ? 1.015 : 1.0,
        duration: const Duration(milliseconds: 180),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.completed
                  ? const [
                      Color(0xFF102B24),
                      Color(0xFF142D35),
                    ]
                  : isHovered
                      ? const [
                          Color(0xFF281644),
                          Color(0xFF102B3A),
                        ]
                      : const [
                          Color(0xFF171720),
                          Color(0xFF171720),
                        ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.completed
                  ? const Color(0xFF00E5A8)
                  : isHovered
                      ? const Color(0xFF9B5CFF)
                      : const Color(0xFF292936),
              width: isHovered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? const Color(0xFF9B5CFF)
                        .withOpacity(0.30)
                    : Colors.transparent,
                blurRadius: isHovered ? 22 : 0,
                spreadRadius: isHovered ? 1 : 0,
              ),
              BoxShadow(
                color: isHovered
                    ? const Color(0xFF00E5FF)
                        .withOpacity(0.12)
                    : Colors.transparent,
                blurRadius: 30,
                offset: const Offset(8, 0),
              ),
            ],
          ),
          child: Row(
            children: [
              Checkbox(
                value: widget.completed,
                activeColor: const Color(0xFF9B5CFF),
                checkColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                onChanged: (value) {
                  widget.onToggle(value ?? false);
                },
              ),

              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(
                    milliseconds: 180,
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: widget.completed
                        ? const Color(0xFF7EE7B5)
                        : const Color(0xFFF3F0FF),
                    decoration: widget.completed
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                  child: Text(widget.task),
                ),
              ),

              IconButton(
                onPressed: widget.onDelete,
                tooltip: 'Delete task',
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Color(0xFF777386),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// BOOM PARTICLE MODEL
// --------------------------------------------------

class BurstParticle {
  final double angle;
  final double speed;
  final double radius;
  final Color color;

  BurstParticle({
    required this.angle,
    required this.speed,
    required this.radius,
    required this.color,
  });
}

// --------------------------------------------------
// BOOM ANIMATION PAINTER
// --------------------------------------------------

class BurstPainter extends CustomPainter {
  final double progress;
  final List<BurstParticle> particles;

  BurstPainter({
    required this.progress,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    for (final particle in particles) {
      final distance = particle.speed * progress;

      final x = center.dx +
          cos(particle.angle) * distance;

      final y = center.dy +
          sin(particle.angle) * distance +
          180 * progress * progress;

      final opacity =
          (1 - progress).clamp(0.0, 1.0);

      final paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      final rect = Rect.fromCenter(
        center: Offset(x, y),
        width: particle.radius * 2,
        height: particle.radius * 2,
      );

      canvas.save();

      canvas.translate(x, y);
      canvas.rotate(progress * 8);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.shift(Offset(-x, -y)),
          const Radius.circular(2),
        ),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant BurstPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
