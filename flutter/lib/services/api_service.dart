import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  // Change this to your machine IP for physical device
  static const baseUrl = 'http://localhost:3000/api';
}

class ApiClient {
  static String? _token;

  static Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  static Future<dynamic> get(String path, {Map<String, String>? query}) async {
    var uri = Uri.parse('${ApiConfig.baseUrl}$path');
    if (query != null) uri = uri.replace(queryParameters: query);
    final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
    return _parse(res);
  }

  static Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final res = await http.post(Uri.parse('${ApiConfig.baseUrl}$path'), headers: _headers, body: jsonEncode(body)).timeout(const Duration(seconds: 15));
    return _parse(res);
  }

  static Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final res = await http.put(Uri.parse('${ApiConfig.baseUrl}$path'), headers: _headers, body: jsonEncode(body)).timeout(const Duration(seconds: 15));
    return _parse(res);
  }

  static Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    final res = await http.patch(Uri.parse('${ApiConfig.baseUrl}$path'), headers: _headers, body: jsonEncode(body)).timeout(const Duration(seconds: 15));
    return _parse(res);
  }

  static Future<dynamic> delete(String path) async {
    final res = await http.delete(Uri.parse('${ApiConfig.baseUrl}$path'), headers: _headers).timeout(const Duration(seconds: 15));
    return _parse(res);
  }

  static dynamic _parse(http.Response res) {
    final data = jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 400) throw ApiException(res.statusCode, data['error'] ?? 'Erreur inconnue');
    return data;
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override String toString() => message;
}

class AuthService {
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final data = await ApiClient.post('/auth/login', {'email': email, 'password': password});
    await ApiClient.setToken(data['token']);
    return data;
  }

  static Future<Map<String, dynamic>> register(String email, String password, String firstName, String lastName, String jobTitle) async {
    final data = await ApiClient.post('/auth/register', {'email': email, 'password': password, 'first_name': firstName, 'last_name': lastName, 'job_title': jobTitle});
    await ApiClient.setToken(data['token']);
    return data;
  }

  static Future<Map<String, dynamic>> getMe() async => await ApiClient.get('/auth/me');
  static Future<void> logout() => ApiClient.clearToken();
}

class DashboardService {
  static Future<Map<String, dynamic>> get() async => await ApiClient.get('/dashboard');
}

class ProjectsService {
  static Future<List> getAll({String? status, String? search}) async {
    final q = <String, String>{};
    if (status != null && status != 'Tous') q['status'] = status;
    if (search != null && search.isNotEmpty) q['search'] = search;
    return await ApiClient.get('/projects', query: q);
  }
  static Future<Map<String, dynamic>> getOne(int id) async => await ApiClient.get('/projects/$id');
  static Future<Map<String, dynamic>> create(Map<String, dynamic> data) async => await ApiClient.post('/projects', data);
  static Future<Map<String, dynamic>> update(int id, Map<String, dynamic> data) async => await ApiClient.put('/projects/$id', data);
  static Future<void> delete(int id) async => await ApiClient.delete('/projects/$id');
  static Future<void> addMember(int projectId, int userId) async => await ApiClient.post('/projects/$projectId/members/$userId', {});
  static Future<void> removeMember(int projectId, int userId) async => await ApiClient.delete('/projects/$projectId/members/$userId');
}

class TasksService {
  static Future<List> getAll({String? status, String? priority, int? projectId, int? assigneeId, String? search}) async {
    final q = <String, String>{};
    if (status != null && status != 'Toutes') q['status'] = status;
    if (priority != null) q['priority'] = priority;
    if (projectId != null) q['project_id'] = '$projectId';
    if (assigneeId != null) q['assignee_id'] = '$assigneeId';
    if (search != null && search.isNotEmpty) q['search'] = search;
    return await ApiClient.get('/tasks', query: q);
  }
  static Future<Map<String, dynamic>> create(Map<String, dynamic> data) async => await ApiClient.post('/tasks', data);
  static Future<Map<String, dynamic>> update(int id, Map<String, dynamic> data) async => await ApiClient.put('/tasks/$id', data);
  static Future<Map<String, dynamic>> updateStatus(int id, String status) async => await ApiClient.patch('/tasks/$id/status', {'status': status});
  static Future<void> delete(int id) async => await ApiClient.delete('/tasks/$id');
}

class MeetingsService {
  static Future<List> getAll({String? from, String? to}) async {
    final q = <String, String>{};
    if (from != null) q['from'] = from;
    if (to != null) q['to'] = to;
    return await ApiClient.get('/meetings', query: q);
  }
  static Future<List> getUpcoming() async => await ApiClient.get('/meetings/upcoming');
  static Future<Map<String, dynamic>> create(Map<String, dynamic> data) async => await ApiClient.post('/meetings', data);
  static Future<Map<String, dynamic>> update(int id, Map<String, dynamic> data) async => await ApiClient.put('/meetings/$id', data);
  static Future<void> delete(int id) async => await ApiClient.delete('/meetings/$id');
}

class DocumentsService {
  static Future<List> getAll({int? projectId, String? fileType, String? search}) async {
    final q = <String, String>{};
    if (projectId != null) q['project_id'] = '$projectId';
    if (fileType != null) q['file_type'] = fileType;
    if (search != null && search.isNotEmpty) q['search'] = search;
    return await ApiClient.get('/documents', query: q);
  }
  static Future<Map<String, dynamic>> getStats() async => await ApiClient.get('/documents/stats');
  static Future<void> delete(int id) async => await ApiClient.delete('/documents/$id');
  static String getDownloadUrl(int id) => '${ApiConfig.baseUrl}/documents/$id/download';
}

class UsersService {
  static Future<List> getAll({String? search}) async {
    final q = <String, String>{};
    if (search != null && search.isNotEmpty) q['search'] = search;
    return await ApiClient.get('/users', query: q);
  }
  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async => await ApiClient.put('/users/me', data);
  static Future<Map<String, dynamic>> getMyStats() async => await ApiClient.get('/users/me/stats');
  static Future<void> changePassword(String oldPwd, String newPwd) async => await ApiClient.post('/users/me/change-password', {'old_password': oldPwd, 'new_password': newPwd});
}

class HistoryService {
  static Future<List> getAll({String? entityType, int limit = 50}) async {
    final q = <String, String>{'limit': '$limit'};
    if (entityType != null) q['entity_type'] = entityType;
    return await ApiClient.get('/history', query: q);
  }
  static Future<Map<String, dynamic>> getStats() async => await ApiClient.get('/history/stats');
  static Future<List> getNotifications() async => await ApiClient.get('/history/notifications');
  static Future<void> markAllRead() async => await ApiClient.put('/history/notifications/read-all', {});
}
