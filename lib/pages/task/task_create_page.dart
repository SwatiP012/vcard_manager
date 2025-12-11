import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vcard_project/models/task_model.dart';
import 'package:vcard_project/providers/task_provider.dart';

class TaskCreatePage extends StatefulWidget {
  static const String routeName = "create";

  const TaskCreatePage({super.key});

  @override
  State<TaskCreatePage> createState() => _TaskCreatePageState();
}

class _TaskCreatePageState extends State<TaskCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final assignedToController = TextEditingController();

  bool _loading = false;
  DateTime? _dueDate;
  String _status = 'TODO';
  String? _priority;

  final List<String> _statuses = ['TODO', 'IN_PROGRESS', 'DONE'];
  final List<String> _priorities = ['Low', 'Medium', 'High'];

  @override
  void initState() {
    super.initState();
    titleController.addListener(() => setState(() {}));
    descController.addListener(() => setState(() {}));
    assignedToController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    titleController.removeListener(() {});
    descController.removeListener(() {});
    assignedToController.removeListener(() {});
    titleController.dispose();
    descController.dispose();
    assignedToController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  String _formatDate(DateTime d) {
    return "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final task = TaskModel(
      id: null,
      title: titleController.text.trim(),
      description: descController.text.trim(),
      dueDate: _dueDate != null ? _dueDate!.toIso8601String() : null,
      assignedTo: assignedToController.text.trim().isEmpty
          ? null
          : assignedToController.text.trim(),
      status: _status,
      priority: _priority,
    );

    try {
      await Provider.of<TaskProvider>(context, listen: false).addTask(task);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task created')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating task: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _fieldDec(
      {required String label, IconData? icon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFF6B46C1);
    final warmYellow = const Color(0xFFF6BF11);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        centerTitle: true,
        title: const Text('Create Task'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            children: [
              Container(
                height: 96,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B46C1), Color(0xFF9F8BF8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 18,
                        offset: Offset(0, 8))
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('New Task',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600)),
                            SizedBox(height: 6),
                            Text('Create tasks quickly — keep things flowing',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 13)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                            color: Colors.white24, shape: BoxShape.circle),
                        child: const CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 22,
                          child: Icon(Icons.task_alt, color: Color(0xFF6B46C1)),
                        ),
                      )
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: titleController,
                          decoration: _fieldDec(
                              label: 'Title',
                              icon: Icons.task_alt,
                              hint: 'Enter task title'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter title'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: descController,
                          decoration: _fieldDec(
                              label: 'Description',
                              icon: Icons.description,
                              hint: 'Describe the task'),
                          minLines: 2,
                          maxLines: 5,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter description'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: assignedToController,
                          decoration: _fieldDec(
                              label: 'Assign to',
                              icon: Icons.person,
                              hint: 'Person or team (optional)'),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: _pickDueDate,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border:
                                        Border.all(color: Colors.transparent),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12, horizontal: 12),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.calendar_today,
                                          size: 20, color: Colors.black54),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          _dueDate == null
                                              ? 'Choose a date'
                                              : _formatDate(_dueDate!),
                                          style: TextStyle(
                                              color: _dueDate == null
                                                  ? Colors.black45
                                                  : Colors.black87),
                                        ),
                                      ),
                                      const Icon(Icons.chevron_right,
                                          color: Colors.black38)
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String?>(
                                value: _priority,
                                decoration: InputDecoration(
                                  labelText: 'Priority',
                                  prefixIcon: const Icon(Icons.priority_high),
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none),
                                ),
                                items: [null, ..._priorities].map((p) {
                                  if (p == null) {
                                    return const DropdownMenuItem<String?>(
                                        value: null, child: Text('None'));
                                  }
                                  return DropdownMenuItem<String?>(
                                      value: p, child: Text(p));
                                }).toList(),
                                onChanged: (v) => setState(() => _priority = v),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          value: _status,
                          decoration: InputDecoration(
                            labelText: 'Status',
                            prefixIcon: const Icon(Icons.info_outline),
                            filled: true,
                            fillColor: Colors.white,
                            isDense: true,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none),
                          ),
                          items: _statuses
                              .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.replaceAll('_', ' '))))
                              .toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => _status = v);
                          },
                        ),

                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: _loading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white))
                                    : const Icon(Icons.save_outlined),
                                label:
                                    Text(_loading ? 'Saving...' : 'Save Task'),
                                onPressed: _loading ? null : _save,
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                  backgroundColor: warmYellow,
                                  foregroundColor: Colors.black87,
                                  elevation: 6,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: _loading
                                  ? null
                                  : () => Navigator.pop(context),
                              child: const Text('Cancel'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14, horizontal: 18),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Row(
                    children: [
                      const Icon(Icons.preview_outlined,
                          size: 28, color: Colors.black87),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              titleController.text.isEmpty
                                  ? 'Title preview'
                                  : titleController.text,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              descController.text.isEmpty
                                  ? 'Description preview'
                                  : descController.text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.black54),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Chip(
                                    label: Text(
                                        'Status: ${_status.replaceAll('_', ' ')}')),
                                Chip(
                                    label: Text(
                                        'Priority: ${_priority ?? "None"}')),
                                Chip(
                                    label: Text(
                                        'Due: ${_dueDate != null ? _formatDate(_dueDate!) : "None"}')),
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
