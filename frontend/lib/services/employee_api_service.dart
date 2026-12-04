import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/employee.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class EmployeeApiService {
  EmployeeApiService({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? resolveDefaultBaseUrl(),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static String resolveDefaultBaseUrl() {
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) return envUrl;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://192.168.138.93:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  Map<String, String> get _headers => const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  Future<List<Employee>> fetchEmployees({
    String? search,
    String? status,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (status != null && status.isNotEmpty && status != 'all') {
      queryParams['status'] = status;
    }

    final uri = Uri.parse('$baseUrl/employees')
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    final response = await _client.get(uri, headers: _headers);
    if (response.statusCode != 200) {
      throw ApiException(
        'Failed to load employees (HTTP ${response.statusCode})',
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = decoded['data'] as List<dynamic>;
    return data
        .map((item) => Employee.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Employee> createEmployee({
    required String name,
    required String email,
    required String department,
    required String designation,
    required String joinedAt,
    bool isActive = true,
  }) async {
    final uri = Uri.parse('$baseUrl/employees');
    final response = await _client.post(
      uri,
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'department': department,
        'designation': designation,
        'joined_at': joinedAt,
        'is_active': isActive,
      }),
    );

    if (response.statusCode != 201) {
      throw ApiException(
        _extractErrorMessage(response.body, response.statusCode),
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Employee.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<Employee> updateEmployee(
    int id, {
    String? name,
    String? email,
    String? department,
    String? designation,
    String? joinedAt,
    bool? isActive,
  }) async {
    final payload = <String, dynamic>{
      'name': ?name,
      'email': ?email,
      'department': ?department,
      'designation': ?designation,
      'joined_at': ?joinedAt,
      'is_active': ?isActive,
    };

    final uri = Uri.parse('$baseUrl/employees/$id');
    final response = await _client.patch(
      uri,
      headers: _headers,
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      throw ApiException(
        _extractErrorMessage(response.body, response.statusCode),
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Employee.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<Employee> toggleEmployeeActive(int id, bool isActive) =>
      updateEmployee(id, isActive: isActive);

  Future<void> deleteEmployee(int id) async {
    final uri = Uri.parse('$baseUrl/employees/$id');
    final response = await _client.delete(uri, headers: _headers);
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw ApiException(
        'Failed to delete employee (HTTP ${response.statusCode})',
        statusCode: response.statusCode,
      );
    }
  }

  String _extractErrorMessage(String body, int statusCode) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      if (decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } catch (_) {
      // Fallback to status code message below.
    }
    return 'Request failed (HTTP $statusCode)';
  }
}
