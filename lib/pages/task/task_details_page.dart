import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';

class TaskDetailsPage extends StatefulWidget {
  static const String routeName = "task_details";

  final TaskModel task;

  const TaskDetailsPage({super.key, required this.task});

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  static const List<String> statuses = ['TODO', 'IN_PROGRESS', 'DONE'];

  late String _status;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _status = (widget.task.status ?? 'TODO').toString().toUpperCase();
  }

  Future<void> _saveStatus() async {
    setState(() => _loading = true);
    try {
      await Provider.of<TaskProvider>(context, listen: false)
          .updateTaskStatus(widget.task.id!, _status);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Status updated')));
      Navigator.pop(context); // optionally return to previous screen
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Update failed: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'TODO':
        return Colors.orange;
      case 'IN_PROGRESS':
        return Colors.blue;
      case 'DONE':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatDue(dynamic due) {
    if (due == null) return 'No due date';
    if (due is DateTime) {
      return '${due.day}/${due.month}/${due.year}';
    }
    return due.toString();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.task;
    final statusColor = _statusColor(_status);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        elevation: 1,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            tooltip: 'Save',
            icon: const Icon(Icons.save_outlined),
            onPressed: _loading ? null : _saveStatus,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 14.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: statusColor.withOpacity(0.12),
                      child: Icon(
                        _status == 'DONE'
                            ? Icons.check
                            : (_status == 'IN_PROGRESS'
                                ? Icons.autorenew
                                : Icons.schedule),
                        color: statusColor,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.title ?? '',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          if ((t.description ?? '').isNotEmpty)
                            Text(
                              t.description ?? '',
                              style: const TextStyle(color: Colors.black87),
                            ),
                          const SizedBox(height: 12),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              Chip(
                                avatar:
                                    const Icon(Icons.calendar_today, size: 16),
                                label: Text(_formatDue(t.dueDate)),
                              ),
                              if (t.priority != null)
                                Chip(
                                  avatar:
                                      const Icon(Icons.priority_high, size: 16),
                                  label: Text('Priority: ${t.priority}'),
                                ),
                              if (t.assignedTo != null)
                                Chip(
                                  avatar: const Icon(Icons.person, size: 16),
                                  label: Text('Assigned: ${t.assignedTo}'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Status',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _status,
                            items: statuses
                                .map((s) => DropdownMenuItem(
                                      value: s,
                                      child: Row(
                                        children: [
                                          Icon(
                                            s == 'DONE'
                                                ? Icons.check
                                                : (s == 'IN_PROGRESS'
                                                    ? Icons.autorenew
                                                    : Icons.schedule),
                                            size: 18,
                                            color: _statusColor(s),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(s.replaceAll('_', ' ')),
                                        ],
                                      ),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _status = v);
                            },
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _status.replaceAll('_', ' '),
                                style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 6),
                              Icon(Icons.circle, size: 10, color: statusColor),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _loading
                  ? const SizedBox(
                      height: 52,
                      child: Center(child: CircularProgressIndicator()))
                  : SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: const Text('Save status'),
                        onPressed: _saveStatus,
                        style: ElevatedButton.styleFrom(
                          textStyle: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
