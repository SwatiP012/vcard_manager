import 'dart:async';
import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_api.dart';

class TaskProvider extends ChangeNotifier {
  final TaskApi api = TaskApi();

  List<TaskModel> _tasks = [];
  List<TaskModel> get tasks => _tasks;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String? _statusFilter; 
  String? get statusFilter => _statusFilter;

  Timer? _debounce;

  Future<void> loadTasks() async {
    try {
      final fetched = await api.getTasks();
      _tasks = fetched;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addTask(TaskModel task) async {
    final created = await api.createTask(task);
    _tasks.insert(0, created);
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await api.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void updateLocalTask(TaskModel updated) {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      _tasks[idx] = updated;
      notifyListeners();
    }
  }

  void setSearchQuery(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _searchQuery = q.trim();
      notifyListeners();
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    _searchQuery = '';
    notifyListeners();
  }

  void setStatusFilter(String? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    notifyListeners();
  }

  List<TaskModel> get filteredTasks {
    final q = _searchQuery.toLowerCase();
    return _tasks.where((t) {
      if (_statusFilter != null && _statusFilter!.isNotEmpty) {
        if ((t.status ?? '').toUpperCase() != _statusFilter!.toUpperCase()) {
          return false;
        }
      }

      if (q.isEmpty) return true;

      final title = (t.title ?? '').toLowerCase();
      final desc = (t.description ?? '').toLowerCase();
      final due = (t.dueDate ?? '').toLowerCase();

      return title.contains(q) || desc.contains(q) || due.contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> updateTaskStatus(String id, String newStatus) async {
    await api.updateTaskStatus(id, newStatus);

    // update locally
    final i = tasks.indexWhere((t) => t.id == id);
    if (i != -1) {
      tasks[i].status = newStatus;
    }

    notifyListeners();
  }

  updateStatus(String s, String t) {}
}
