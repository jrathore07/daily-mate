import 'dart:convert';
import 'package:http/http.dart' as http;
import 'device_service.dart';

class TaskApi {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8081',
  );

  static const String tasksUrl = '$baseUrl/api/tasks';

  static Future<Map<String, String>> _headers() async {
    final deviceId = await DeviceService.getDeviceId();

    return {
      'Content-Type': 'application/json',
      'X-Device-Id': deviceId,
    };
  }

  static Future<List<dynamic>> getTasks() async {
    final response = await http.get(
      Uri.parse(tasksUrl),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception('Failed to load tasks: ${response.statusCode}');
  }

  static Future<List<dynamic>> getHistory() async {
    final response = await http.get(
      Uri.parse('$tasksUrl/history'),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception('Failed to load history: ${response.statusCode}');
  }

  static Future<Map<String, dynamic>> addTask(String title) async {
    final response = await http.post(
      Uri.parse(tasksUrl),
      headers: await _headers(),
      body: jsonEncode({'title': title, 'completed': false}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Failed to add task: ${response.statusCode}');
  }

  static Future<void> completeTask(int id) async {
    final response = await http.put(
      Uri.parse('$tasksUrl/$id/complete'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to complete task: ${response.statusCode}');
    }
  }

  static Future<void> uncompleteTask(int id) async {
  final response = await http.put(
    Uri.parse('$tasksUrl/$id/uncomplete'),
    headers: await _headers(),
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to uncomplete task: ${response.statusCode}');
  }
}

  static Future<void> deleteTask(int id) async {
    final response = await http.delete(
      Uri.parse('$tasksUrl/$id'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete task: ${response.statusCode}');
    }
  }
}