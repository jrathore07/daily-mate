
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/task_api.dart';
import 'screens/history_screen.dart';

void main() {
  runApp(const DailyMateApp());
}

// --------------------------------------------------
// APP + SAVED THEME
// --------------------------------------------------

class DailyMateApp extends StatefulWidget {
  const DailyMateApp({super.key});

  @override
  State<DailyMateApp> createState() => _DailyMateAppState();
}

class _DailyMateAppState extends State<DailyMateApp> {
  bool limeTheme = false;

  @override
  void initState() {
    super.initState();
    loadTheme();
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      limeTheme = prefs.getBool('lime_theme') ?? false;
    });
  }

  Future<void> changeTheme() async {
    final newValue = !limeTheme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lime_theme', newValue);

    if (!mounted) return;

    setState(() {
      limeTheme = newValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = limeTheme
        ? const Color(0xFFD6FF45)
        : const Color(0xFF9B5CFF);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DailyMate',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09090F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ),
      ),
      home: HomeScreen(
        limeTheme: limeTheme,
        onThemeChanged: changeTheme,
      ),
    );
  }
}

// --------------------------------------------------
// HOME SCREEN
// --------------------------------------------------

class HomeScreen extends StatefulWidget {
  final bool limeTheme;
  final VoidCallback onThemeChanged;

  const HomeScreen({
    super.key,
    required this.limeTheme,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  final Random random = Random();
  final TextEditingController taskController = TextEditingController();

  List<Map<String, dynamic>> taskItems = [];

  bool isLoading = true;
  String? errorMessage;

  // Prevent multiple simultaneous requests for the same task.
  final Set<int> updatingTaskIds = {};

  List<String> get tasks =>
      taskItems.map((task) => task['title'] as String).toList();

  List<bool> get isCompleted =>
      taskItems.map((task) => task['completed'] as bool).toList();

  Color get accent => widget.limeTheme
      ? const Color(0xFFD6FF45)
      : const Color(0xFF9B5CFF);

  Color get secondaryAccent => widget.limeTheme
      ? const Color(0xFFB5F33B)
      : const Color(0xFF00E5FF);

  Color get textColor => const Color(0xFFF3F0FF);
  Color get mutedColor => const Color(0xFF9994AA);
  Color get cardColor => const Color(0xFF171720);

  List<Color> get progressGradient => widget.limeTheme
      ? const [
          Color(0xFF202C10),
          Color(0xFF18291E),
          Color(0xFF292D12),
        ]
      : const [
          Color(0xFF21103D),
          Color(0xFF102A3A),
          Color(0xFF28152F),
        ];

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

  int get completedTasks =>
      isCompleted.where((done) => done).length;

  double get progress {
    if (tasks.isEmpty) return 0;
    return completedTasks / tasks.length;
  }

  // --------------------------------------------------
  // LOAD TASKS
  // --------------------------------------------------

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

  // --------------------------------------------------
  // INIT
  // --------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadTasks();

    final particleColors = widget.limeTheme
        ? [
            const Color(0xFFD6FF45),
            const Color(0xFFB5F33B),
            const Color(0xFFFFE66D),
            const Color(0xFF7CFFB2),
            const Color(0xFFFFFFFF),
          ]
        : [
            const Color(0xFF9B5CFF),
            const Color(0xFF00E5FF),
            const Color(0xFFFF4FD8),
            const Color(0xFFFFD166),
            const Color(0xFF7CFFB2),
          ];

    for (int i = 0; i < 75; i++) {
      particles.add(
        BurstParticle(
          angle: random.nextDouble() * pi * 2,
          speed: 80 + random.nextDouble() * 260,
          radius: 3 + random.nextDouble() * 5,
          color: particleColors[random.nextInt(5)],
        ),
      );
    }

    boomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    boomController.addListener(() {
      if (mounted) setState(() {});
    });

    boomController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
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
    final title = taskController.text.trim();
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
  // TOGGLE TASK - COMPLETE / UNCOMPLETE
  // --------------------------------------------------

  Future<void> toggleTask(int index, bool value) async {
    if (index < 0 || index >= taskItems.length) return;

    final id = taskItems[index]['id'] as int;

    // Avoid duplicate requests.
    if (updatingTaskIds.contains(id)) return;

    // No API request if state is already the same.
    if (taskItems[index]['completed'] == value) return;

    setState(() {
      updatingTaskIds.add(id);
    });

    try {
      if (value) {
        // Pending -> Completed
        await TaskApi.completeTask(id);
      } else {
        // Completed -> Pending
        await TaskApi.uncompleteTask(id);
      }

      if (!mounted) return;

      setState(() {
        final taskIndex =
            taskItems.indexWhere((task) => task['id'] == id);

        if (taskIndex != -1) {
          taskItems[taskIndex]['completed'] = value;
          taskItems[taskIndex]['completedAt'] =
              value ? DateTime.now().toIso8601String() : null;
        }
      });

      // Celebrate only when a task is completed.
      if (value) {
        celebrateTask();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Could not complete task. Please try again!'
                : 'Could not undo task. Please try again!',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          updatingTaskIds.remove(id);
        });
      }
    }
  }

  // --------------------------------------------------
  // DELETE TASK
  // --------------------------------------------------

  Future<void> deleteTask(int index) async {
    if (index < 0 || index >= taskItems.length) return;

    final id = taskItems[index]['id'] as int;

    try {
      await TaskApi.deleteTask(id);

      if (!mounted) return;

      setState(() {
        taskItems.removeWhere((task) => task['id'] == id);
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
  // OPEN HISTORY
  // --------------------------------------------------

  void openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryScreen(
          limeTheme: widget.limeTheme,
        ),
      ),
    );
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
      backgroundColor: const Color(0xFF09090F),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              children: [
                // HEADER
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hey, legend! ✨',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Aaj ka kaam, aaj hi... theoretically.',
                            style: TextStyle(
                              fontSize: 13,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: openHistory,
                      tooltip: 'History',
                      icon: Icon(
                        Icons.history_rounded,
                        color: accent,
                        size: 27,
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onThemeChanged,
                      tooltip: 'Change theme',
                      icon: Icon(
                        widget.limeTheme
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: secondaryAccent,
                        size: 25,
                      ),
                    ),
                    const Text(
                      '🦥',
                      style: TextStyle(fontSize: 34),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // PROGRESS CARD
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: progressGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.35),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.20),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "TODAY'S VIBE",
                        style: TextStyle(
                          color: secondaryAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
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
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.10),
                          valueColor:
                              AlwaysStoppedAnimation(secondaryAccent),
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

                // ADD TASK
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF343044),
                          ),
                        ),
                        child: TextField(
                          controller: taskController,
                          onSubmitted: (_) => addTask(),
                          style: TextStyle(
                            color: textColor,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Add a task, bestie...',
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: mutedColor,
                            ),
                            prefixIcon: Icon(
                              Icons.edit_note_rounded,
                              color: secondaryAccent,
                            ),
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 16),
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
                          backgroundColor: accent,
                          foregroundColor: widget.limeTheme
                              ? const Color(0xFF151A0A)
                              : Colors.white,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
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

                // TASK HEADING
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'My Tasks 🎯',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${tasks.length} tasks',
                        style: TextStyle(
                          color: accent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // LOADING
                if (isLoading)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(25),
                      child: CircularProgressIndicator(color: accent),
                    ),
                  ),

                // ERROR
                if (!isLoading && errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Text(
                          errorMessage!,
                          style: TextStyle(color: textColor),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                            });
                            loadTasks();
                          },
                          child: Text(
                            'Try again',
                            style: TextStyle(color: accent),
                          ),
                        ),
                      ],
                    ),
                  ),

                // EMPTY STATE
                if (!isLoading &&
                    errorMessage == null &&
                    tasks.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF292936),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          '🫠',
                          style: TextStyle(fontSize: 36),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No tasks. No drama.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Add something before the day disappears!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: mutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                // TASK LIST
                ...List.generate(
                  tasks.length,
                  (index) {
                    final id = taskItems[index]['id'] as int;

                    return TaskTile(
                      key: ValueKey(id),
                      task: tasks[index],
                      completed: isCompleted[index],
                      limeTheme: widget.limeTheme,
                      isUpdating: updatingTaskIds.contains(id),
                      onToggle: (value) {
                        toggleTask(index, value);
                      },
                      onDelete: () {
                        deleteTask(index);
                      },
                    );
                  },
                ),

                const SizedBox(height: 18),

                // RANDOM DIALOGUE
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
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
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: secondaryAccent,
                    ),
                  ),
                ),

                const SizedBox(height: 18),
              ],
            ),

            // BOOM CELEBRATION
            if (showBoom)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: boomController,
                    builder: (context, child) {
                      final value = boomController.value;

                      final scale = value < 0.35
                          ? 0.4 + value * 2.2
                          : 1.17 - (value - 0.35) * 0.25;

                      final opacity =
                          (1 - value).clamp(0.0, 1.0);

                      return Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: BurstPainter(
                                progress: value,
                                particles: particles,
                              ),
                            ),
                          ),
                          Center(
                            child: Opacity(
                              opacity: opacity,
                              child: Transform.scale(
                                scale: scale,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                    vertical: 18,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: widget.limeTheme
                                          ? const [
                                              Color(0xFFD6FF45),
                                              Color(0xFF8DDB36),
                                            ]
                                          : const [
                                              Color(0xFF9B5CFF),
                                              Color(0xFFFF4FD8),
                                            ],
                                    ),
                                    borderRadius:
                                        BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: accent.withValues(alpha: 0.55),
                                        blurRadius: 35,
                                        spreadRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    'BOOM! 💥',
                                    style: TextStyle(
                                      color: widget.limeTheme
                                          ? const Color(0xFF151A0A)
                                          : Colors.white,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w900,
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
// TASK TILE
// --------------------------------------------------

class TaskTile extends StatefulWidget {
  final String task;
  final bool completed;
  final bool limeTheme;
  final bool isUpdating;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.completed,
    required this.limeTheme,
    required this.isUpdating,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile> {
  bool isHovered = false;

  Color get accent => widget.limeTheme
      ? const Color(0xFFD6FF45)
      : const Color(0xFF9B5CFF);

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => isHovered = true);
      },
      onExit: (_) {
        setState(() => isHovered = false);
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
                  ? widget.limeTheme
                      ? const [
                          Color(0xFF263516),
                          Color(0xFF1D3020),
                        ]
                      : const [
                          Color(0xFF102B24),
                          Color(0xFF142D35),
                        ]
                  : isHovered
                      ? widget.limeTheme
                          ? const [
                              Color(0xFF293516),
                              Color(0xFF1C3025),
                            ]
                          : const [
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
                  ? widget.limeTheme
                      ? const Color(0xFFD6FF45)
                      : const Color(0xFF00E5A8)
                  : isHovered
                      ? accent
                      : const Color(0xFF292936),
              width: isHovered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isHovered
                    ? accent.withValues(alpha: 0.25)
                    : Colors.transparent,
                blurRadius: isHovered ? 22 : 0,
                spreadRadius: isHovered ? 1 : 0,
              ),
            ],
          ),
          child: Row(
            children: [
              Checkbox(
                value: widget.completed,
                activeColor: accent,
                checkColor: widget.limeTheme
                    ? const Color(0xFF151A0A)
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                onChanged: widget.isUpdating
                    ? null
                    : (value) {
                        widget.onToggle(value ?? false);
                      },
              ),

              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: widget.completed
                        ? widget.limeTheme
                            ? const Color(0xFFD6FF45)
                            : const Color(0xFF7EE7B5)
                        : const Color(0xFFF3F0FF),
                    decoration: widget.completed
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                  child: Text(widget.task),
                ),
              ),

              if (widget.isUpdating)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: accent,
                    ),
                  ),
                )
              else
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

      final x = center.dx + cos(particle.angle) * distance;
      final y = center.dy +
          sin(particle.angle) * distance +
          180 * progress * progress;

      final opacity = (1 - progress).clamp(0.0, 1.0);

      final paint = Paint()
        ..color = particle.color.withValues(alpha: opacity)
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
