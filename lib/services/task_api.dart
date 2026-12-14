
import 'dart:convert';
import 'package:http/http.dart' as http;

class TaskApi {
  // Default: Chrome / Windows local backend.
  // Android emulator ke liye 10.0.2.2 use karna.
  // Physical phone ke liye laptop ka Wi-Fi IPv4 address use karna.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8081',
  );

  static const String tasksUrl = '$baseUrl/api/tasks';

  // GET: Fetch all tasks
  static Future<List<dynamic>> getTasks() async {
    final response = await http.get(Uri.parse(tasksUrl));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception('Failed to load tasks: ${response.statusCode}');
  }

  // POST: Add a new task
  static Future<Map<String, dynamic>> addTask(String title) async {
    final response = await http.post(
      Uri.parse(tasksUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'completed': false,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Failed to add task: ${response.statusCode}');
  }

  // PUT: Mark task as completed
  static Future<void> completeTask(int id) async {
    final response = await http.put(
      Uri.parse('$tasksUrl/$id/complete'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to complete task: ${response.statusCode}');
    }
  }

  // DELETE: Delete a task
  static Future<void> deleteTask(int id) async {
    final response = await http.delete(
      Uri.parse('$tasksUrl/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete task: ${response.statusCode}');
    }
  }
}
