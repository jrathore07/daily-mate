
import 'package:flutter/material.dart';
import '../services/task_api.dart';

class HistoryScreen extends StatefulWidget {
  final bool limeTheme;

  const HistoryScreen({
    super.key,
    required this.limeTheme,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<dynamic>> historyFuture;

  Color get accent => widget.limeTheme
      ? const Color(0xFFD6FF45)
      : const Color(0xFF9B5CFF);

  Color get background => const Color(0xFF09090F);
  Color get cardColor => const Color(0xFF171720);

  @override
  void initState() {
    super.initState();
    historyFuture = TaskApi.getHistory();
  }

  Future<void> refreshHistory() async {
    setState(() {
      historyFuture = TaskApi.getHistory();
    });
    await historyFuture;
  }

  Map<String, List<Map<String, dynamic>>> groupTasks(
      List<dynamic> data) {
    final Map<String, List<Map<String, dynamic>>> groups = {};

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (final item in data) {
      final task = Map<String, dynamic>.from(item);
      final completedAt = DateTime.tryParse(
        task['completedAt']?.toString() ?? '',
      )?.toLocal();

      if (completedAt == null) continue;

      final date = DateTime(
        completedAt.year,
        completedAt.month,
        completedAt.day,
      );

      String label;

      if (date == today) {
        label = 'TODAY';
      } else if (date == yesterday) {
        label = 'YESTERDAY';
      } else {
        label =
            '${date.day.toString().padLeft(2, '0')} '
            '${_month(date.month)} ${date.year}';
      }

      groups.putIfAbsent(label, () => []);
      groups[label]!.add(task);
    }

    return groups;
  }

  String _month(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  String _time(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return '';

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Your History 📚',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: refreshHistory,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: accent),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'History load nahi hui 😕',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: refreshHistory,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }

          final groups = groupTasks(snapshot.data ?? []);

          if (groups.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('📭', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  const Text(
                    'No history yet!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Complete some tasks. Your wins will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF9994AA)),
                  ),
                ],
              ),
            );
          }

          final entries = groups.entries.toList();

          return RefreshIndicator(
            color: accent,
            onRefresh: refreshHistory,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '${snapshot.data!.length} TASKS COMPLETED 🎉',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 22),

                for (final entry in entries) ...[
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        entry.key,
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Divider(
                          color: accent.withValues(alpha:0.2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  for (final task in entry.value)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: accent.withValues(alpha:0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: accent,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              task['title']?.toString() ?? 'Task',
                              style: const TextStyle(
                                color: Color(0xFFF3F0FF),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            _time(task['completedAt']),
                            style: const TextStyle(
                              color: Color(0xFF9994AA),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 22),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
