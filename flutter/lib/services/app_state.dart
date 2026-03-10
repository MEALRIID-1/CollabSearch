import 'package:flutter/material.dart';
import 'api_service.dart';

// ─── AUTH ──────────────────────────────────────────────────────────────────
class AuthState extends ChangeNotifier {
  Map<String, dynamic>? currentUser;
  bool loading = false;
  String? error;
  bool get isLoggedIn => currentUser != null;

  Future<bool> tryAutoLogin() async {
    await ApiClient.loadToken();
    try {
      currentUser = await AuthService.getMe();
      notifyListeners();
      return true;
    } catch (_) { return false; }
  }

  Future<bool> login(String email, String password) async {
    loading = true; error = null; notifyListeners();
    try {
      final data = await AuthService.login(email, password);
      currentUser = data['user'];
      loading = false; notifyListeners();
      return true;
    } on ApiException catch (e) {
      error = e.message; loading = false; notifyListeners(); return false;
    } catch (_) {
      error = 'Impossible de se connecter au serveur'; loading = false; notifyListeners(); return false;
    }
  }

  Future<bool> register(String email, String password, String firstName, String lastName, String jobTitle) async {
    loading = true; error = null; notifyListeners();
    try {
      final data = await AuthService.register(email, password, firstName, lastName, jobTitle);
      currentUser = data['user'];
      loading = false; notifyListeners();
      return true;
    } on ApiException catch (e) {
      error = e.message; loading = false; notifyListeners(); return false;
    } catch (_) {
      error = 'Impossible de se connecter au serveur'; loading = false; notifyListeners(); return false;
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      currentUser = await UsersService.updateProfile(data);
      notifyListeners(); return true;
    } catch (_) { return false; }
  }

  Future<void> logout() async {
    await AuthService.logout();
    currentUser = null; notifyListeners();
  }
}

// ─── DASHBOARD ─────────────────────────────────────────────────────────────
class DashboardState extends ChangeNotifier {
  Map<String, dynamic>? data;
  bool loading = false;

  Future<void> load() async {
    loading = true; notifyListeners();
    try { data = await DashboardService.get(); }
    catch (_) { data = null; }
    loading = false; notifyListeners();
  }
}

// ─── PROJECTS ──────────────────────────────────────────────────────────────
class ProjectsState extends ChangeNotifier {
  List projects = [];
  bool loading = false;
  String filter = 'Tous';

  void setFilter(String f) { filter = f; load(); }

  Future<void> load({String? search}) async {
    loading = true; notifyListeners();
    try { projects = await ProjectsService.getAll(status: filter, search: search); }
    catch (_) { projects = []; }
    loading = false; notifyListeners();
  }

  Future<bool> create(Map<String, dynamic> data) async {
    try {
      final p = await ProjectsService.create(data);
      projects.insert(0, p); notifyListeners(); return true;
    } catch (_) { return false; }
  }

  Future<bool> update(int id, Map<String, dynamic> data) async {
    try {
      final p = await ProjectsService.update(id, data);
      final idx = projects.indexWhere((x) => x['id'] == id);
      if (idx >= 0) { projects[idx] = p; notifyListeners(); }
      return true;
    } catch (_) { return false; }
  }

  Future<void> delete(int id) async {
    try {
      await ProjectsService.delete(id);
      projects.removeWhere((p) => p['id'] == id); notifyListeners();
    } catch (_) {}
  }
}

// ─── TASKS ─────────────────────────────────────────────────────────────────
class TasksState extends ChangeNotifier {
  List tasks = [];
  bool loading = false;
  String statusFilter = 'Toutes';

  void setStatusFilter(String f) { statusFilter = f; load(); }

  Future<void> load({String? search}) async {
    loading = true; notifyListeners();
    try { tasks = await TasksService.getAll(status: statusFilter, search: search); }
    catch (_) { tasks = []; }
    loading = false; notifyListeners();
  }

  Future<bool> create(Map<String, dynamic> data) async {
    try {
      final t = await TasksService.create(data);
      tasks.insert(0, t); notifyListeners(); return true;
    } catch (_) { return false; }
  }

  Future<bool> update(int id, Map<String, dynamic> data) async {
    try {
      final t = await TasksService.update(id, data);
      final idx = tasks.indexWhere((x) => x['id'] == id);
      if (idx >= 0) { tasks[idx] = t; notifyListeners(); }
      return true;
    } catch (_) { return false; }
  }

  Future<void> updateStatus(int id, String status) async {
    try {
      final t = await TasksService.updateStatus(id, status);
      final idx = tasks.indexWhere((x) => x['id'] == id);
      if (idx >= 0) { tasks[idx] = t; notifyListeners(); }
    } catch (_) {}
  }

  Future<void> delete(int id) async {
    try {
      await TasksService.delete(id);
      tasks.removeWhere((t) => t['id'] == id); notifyListeners();
    } catch (_) {}
  }
}

// ─── MEETINGS ──────────────────────────────────────────────────────────────
class MeetingsState extends ChangeNotifier {
  List meetings = [];
  bool loading = false;

  Future<void> load() async {
    loading = true; notifyListeners();
    try { meetings = await MeetingsService.getAll(); }
    catch (_) { meetings = []; }
    loading = false; notifyListeners();
  }

  List get todayMeetings {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return meetings.where((m) => m['date'] == today).toList();
  }

  List get upcomingMeetings {
    final today = DateTime.now().toIso8601String().split('T')[0];
    return meetings.where((m) {
        final dateStr = m['date'] as String?;
        if (dateStr == null) return false;

        final meetingDate = DateTime.parse(dateStr);
        final todayDate = DateTime.parse(today);

        return meetingDate.isAfter(todayDate);
      }).toList();
    }

  Future<bool> create(Map<String, dynamic> data) async {
    try {
      final m = await MeetingsService.create(data);
      meetings.add(m);
      meetings.sort((a, b) => '${a['date']} ${a['time']}'.compareTo('${b['date']} ${b['time']}'));
      notifyListeners(); return true;
    } catch (_) { return false; }
  }

  Future<void> delete(int id) async {
    try {
      await MeetingsService.delete(id);
      meetings.removeWhere((m) => m['id'] == id); notifyListeners();
    } catch (_) {}
  }
}

// ─── DOCUMENTS ─────────────────────────────────────────────────────────────
class DocumentsState extends ChangeNotifier {
  List documents = [];
  Map<String, dynamic>? stats;
  bool loading = false;

  Future<void> load() async {
    loading = true; notifyListeners();
    try {
      documents = await DocumentsService.getAll();
      stats = await DocumentsService.getStats();
    } catch (_) {}
    loading = false; notifyListeners();
  }

  Future<void> delete(int id) async {
    try {
      await DocumentsService.delete(id);
      documents.removeWhere((d) => d['id'] == id);
      stats = await DocumentsService.getStats();
      notifyListeners();
    } catch (_) {}
  }
}

// ─── TEAM ──────────────────────────────────────────────────────────────────
class TeamState extends ChangeNotifier {
  List members = [];
  bool loading = false;

  Future<void> load({String? search}) async {
    loading = true; notifyListeners();
    try { members = await UsersService.getAll(search: search); }
    catch (_) { members = []; }
    loading = false; notifyListeners();
  }
}

// ─── HISTORY ───────────────────────────────────────────────────────────────
class HistoryState extends ChangeNotifier {
  List events = [];
  Map<String, dynamic>? stats;
  bool loading = false;

  Future<void> load() async {
    loading = true; notifyListeners();
    try {
      events = await HistoryService.getAll();
      stats = await HistoryService.getStats();
    } catch (_) {}
    loading = false; notifyListeners();
  }
}
