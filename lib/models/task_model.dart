class TaskModel {
  String? id;
  String title;
  String description;
  String? dueDate;
  String? assignedTo;
  String? status;

  TaskModel({
    this.id,
    required this.title,
    required this.description,
    this.dueDate,
    this.assignedTo,
    this.status, String? priority,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json["id"]?.toString(),
      title: json["title"] ?? json["name"] ?? "",
      description: json["body"] ?? "",
      dueDate: json["dueAt"],
      assignedTo: json["assigneeId"],
      status: json["status"] ?? "TODO",
    );
  }

  get priority => null;

  Map<String, dynamic> toJson() => {
        "title": title,
        "body": description,
        "dueAt": dueDate,
        "assigneeId": assignedTo,
        "status": status,
      };
}
