import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';

class TaskApi {
  static const String base = "https://api.usedalil.ai/rest";
  static const String apiKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiI2MWZjYWU1Yy1kOGZhLTQzNmEtYjMzOC03N2YzY2Q0YmQzOTkiLCJ0eXBlIjoiQVBJX0tFWSIsIndvcmtzcGFjZUlkIjoiNjFmY2FlNWMtZDhmYS00MzZhLWIzMzgtNzdmM2NkNGJkMzk5IiwidXNlcldvcmtzcGFjZUlkIjoiYmVhNzFkNDAtYjkzZS00YzA0LWE3MTYtNzUzYzgwOWMzOWVjIiwiaWF0IjoxNzY1MzgxMDMxLCJleHAiOjQ5MTg5ODEwMjIsImp0aSI6ImU3ZWQxM2EzLTFmYWUtNDliMS04ZDljLTkxZWEzY2I2ZmExNiJ9.RdbOcSWvRkUVvyXDCBdTtvqJzlrrMdo3d8Xban36ack";
  static const String workspaceId = "61fcae5c-d8fa-436a-b338-77f3cd4bd399";

  Map<String, String> get headers => {
        "Content-Type": "application/json",
        "Authorization": "Bearer $apiKey",
        "X-Workspace-Id": workspaceId,
      };

  Uri _url(String path) => Uri.parse("$base/$path");

  Map<String, dynamic> _clean(Map<String, dynamic> m) {
    final out = <String, dynamic>{};
    m.forEach((k, v) {
      if (v == null) return;
      if (v is String && v.isEmpty) return;
      out[k] = v;
    });
    return out;
  }

  Future<List<TaskModel>> getTasks() async {
    final response = await http.get(_url("tasks"), headers: headers);

    print("GET /tasks -> status: ${response.statusCode}");
    print("GET /tasks -> body: ${response.body}");

    if (response.statusCode == 200) {
      final dynamic jsonData = jsonDecode(response.body);

      if (jsonData is Map &&
          jsonData["data"] != null &&
          jsonData["data"]["tasks"] != null) {
        final Map<String, dynamic> data =
            Map<String, dynamic>.from(jsonData["data"]);
        final List raw = List.from(data["tasks"]);
        return raw
            .map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return [];
    }

    throw Exception(
        "Failed to fetch tasks: ${response.statusCode} - ${response.body}");
  }

  Future<TaskModel> createTask(TaskModel task,
      {String? maybeAssigneeId, String? maybeGroupId}) async {
    final rawPayload = <String, dynamic>{
      "title": task.title ?? "",
      "bodyV2": {
        "markdown": task.description ?? "",
        "blocknote":
            "" 
      },
      if (task.dueDate != null) "dueAt": task.dueDate,
      "status": task.status ?? "TODO",
      if (maybeAssigneeId != null && maybeAssigneeId.isNotEmpty)
        "assigneeId": maybeAssigneeId,
      if (maybeGroupId != null && maybeGroupId.isNotEmpty)
        "groupId": maybeGroupId,
    };

    final payload = _clean(rawPayload);

    print("POST /tasks -> payload: ${jsonEncode(payload)}");

    final response = await http.post(_url("tasks"),
        headers: headers, body: jsonEncode(payload));
    print("POST /tasks -> status: ${response.statusCode}");
    print("POST /tasks -> body: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonData = jsonDecode(response.body);

      if (jsonData is Map && jsonData["data"] != null) {
        final data = jsonData["data"];
        if (data["createTask"] != null)
          return TaskModel.fromJson(data["createTask"]);
        if (data["tasks"] != null && (data["tasks"] as List).isNotEmpty) {
          return TaskModel.fromJson(data["tasks"][0]);
        }
        if (data["task"] != null) return TaskModel.fromJson(data["task"]);
      }

      if (jsonData is Map)
        return TaskModel.fromJson(Map<String, dynamic>.from(jsonData));

      throw Exception("No payload in create response");
    }

    String serverMsg = response.body;
    try {
      final parsed = jsonDecode(response.body);
      if (parsed is Map) {
        if (parsed['messages'] != null)
          serverMsg = parsed['messages'].toString();
        else if (parsed['message'] != null)
          serverMsg = parsed['message'].toString();
      }
    } catch (_) {}

    throw Exception(
        "Failed to create task: ${response.statusCode} - $serverMsg");
  }


  Future<void> deleteTask(String id) async {
    final response = await http.delete(_url("tasks/$id"), headers: headers);

    print("DELETE /tasks/$id -> status: ${response.statusCode}");
    print("DELETE /tasks/$id -> body: ${response.body}");

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
          "Failed to delete task: ${response.statusCode} - ${response.body}");
    }
  }

  Future<void> updateTaskStatus(String id, String status) async {
    final payload = {
      "status": status,
    };

    final response = await http.patch(
      _url("tasks/$id"),
      headers: headers,
      body: jsonEncode(payload),
    );

    print("PATCH /tasks/$id -> ${response.statusCode}");
    print("PATCH Body -> ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Failed to update status: ${response.body}");
    }
  }

}
