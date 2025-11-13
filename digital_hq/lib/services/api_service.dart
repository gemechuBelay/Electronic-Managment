import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class ApiService {
  static const String baseUrl = "https://api.eworeda.com";
  static String? _authToken;

  // Set authentication token
  static void setAuthToken(String token) {
    _authToken = token;
  }

  // Get headers with auth
  static Map<String, String> _getHeaders() {
    final headers = {'Content-Type': 'application/json'};
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  // Login method
  static Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      body: jsonEncode({'email': email, 'password': password}),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _authToken = data['token'];
      return User.fromJson(data['user']);
    } else {
      throw Exception('Login failed: ${response.statusCode}');
    }
  }

  // Get all employees
  static Future<List<User>> getEmployees() async {
    final response = await http.get(
      Uri.parse('$baseUrl/employees'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['employees'] as List)
          .map((userJson) => User.fromJson(userJson))
          .toList();
    } else {
      throw Exception('Failed to fetch employees: ${response.statusCode}');
    }
  }

  // Mark attendance
  static Future<Map<String, dynamic>> markAttendance({
    required String employeeId,
    required double latitude,
    required double longitude,
    required String type, // 'checkin' or 'checkout'
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/attendance/$type'),
      body: jsonEncode({
        'employee_id': employeeId,
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': DateTime.now().toIso8601String(),
      }),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Attendance failed: ${response.statusCode}');
    }
  }

  // Get payroll data
  static Future<Map<String, dynamic>> getPayroll(String employeeId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/payroll/$employeeId'),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch payroll: ${response.statusCode}');
    }
  }

  // Apply for leave
  static Future<Map<String, dynamic>> applyLeave({
    required String employeeId,
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/leaves/apply'),
      body: jsonEncode({
        'employee_id': employeeId,
        'leave_type': leaveType,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'reason': reason,
      }),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Leave application failed: ${response.statusCode}');
    }
  }

  // Send message
  static Future<Map<String, dynamic>> sendMessage({
    required String senderId,
    required String receiverId,
    required String message,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/chat/send'),
      body: jsonEncode({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'message': message,
        'timestamp': DateTime.now().toIso8601String(),
      }),
      headers: _getHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Message sending failed: ${response.statusCode}');
    }
  }
}
