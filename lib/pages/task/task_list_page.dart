import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vcard_project/providers/task_provider.dart';
import 'task_create_page.dart';
import 'task_details_page.dart';

class TaskListPage extends StatefulWidget {
  static const String routeName = "/tasks";

  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _statuses = ['ALL', 'TODO', 'IN_PROGRESS', 'DONE'];
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).loadTasks();
    });
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    Provider.of<TaskProvider>(context, listen: false)
        .setSearchQuery(_searchController.text);
    setState(() {}); // update clear icon
  }

  Future<void> _refresh() async {
    await Provider.of<TaskProvider>(context, listen: false).loadTasks();
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'TODO':
        return const Color(0xFFF59E0B); 
      case 'IN_PROGRESS':
        return const Color(0xFF3B82F6); 
      case 'DONE':
        return const Color(0xFF10B981); 
      default:
        return Colors.grey;
    }
  }

  static String _formatDueDate(dynamic due) {
    if (due == null) return '';
    if (due is DateTime) {
      return "${due.day}/${due.month}/${due.year}";
    }
    return due.toString();
  }

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFF6B46C1);
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text('Tasks'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                Provider.of<TaskProvider>(context, listen: false).loadTasks(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Hero header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B46C1), Color(0xFF9F8BF8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 20,
                        offset: Offset(0, 8))
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text('Tasks',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600)),
                            SizedBox(height: 6),
                            Text('Create, track and complete tasks',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 13)),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(8),
                        child: const CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.task, color: Color(0xFF6B46C1)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Search & filter row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Material(
                      elevation: 3,
                      borderRadius: BorderRadius.circular(12),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: 'Search tasks by title or description',
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    Provider.of<TaskProvider>(context,
                                            listen: false)
                                        .clearSearch();
                                    setState(() {});
                                  },
                                ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onChanged: (_) => _onSearchChanged(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: IconButton(
                      tooltip: 'Clear filters',
                      icon: const Icon(Icons.filter_alt_off),
                      onPressed: () {
                        _searchController.clear();
                        Provider.of<TaskProvider>(context, listen: false)
                            .clearFilters();
                        setState(() {
                          _selectedStatus = null;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),

            // status dropdown + counts
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Consumer<TaskProvider>(
                builder: (context, provider, _) {
                  final results = provider.filteredTasks.length;
                  final total = provider.tasks.length;
                  final selected =
                      _selectedStatus ?? (provider.statusFilter ?? 'ALL');

                  return Row(
                    children: [
                      const Text('Status:',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: const [
                            BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: Offset(0, 3))
                          ],
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selected,
                            items: _statuses
                                .map((s) => DropdownMenuItem<String>(
                                      value: s,
                                      child: Text(s.replaceAll('_', ' ')),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() {
                                _selectedStatus = (v == 'ALL') ? null : v;
                              });
                              if (v == 'ALL') {
                                provider.setStatusFilter(null);
                              } else {
                                provider.setStatusFilter(v);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text('Results: $results / $total',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black54)),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => _refresh(),
                        icon: const Icon(Icons.refresh_outlined),
                        label: const Text('Refresh'),
                        style: TextButton.styleFrom(
                            foregroundColor: accent,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10)),
                      )
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // tasks list
            Expanded(
              child: Consumer<TaskProvider>(
                builder: (context, provider, child) {
                  final tasks = provider.filteredTasks;

                  if (provider.tasks.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: const Center(
                              child: Text(
                                'No tasks yet.\nTap + to create your first task.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 16, color: Colors.black54),
                              ),
                            ),
                          )
                        ],
                      ),
                    );
                  }

                  if (tasks.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: const Center(
                              child: Text(
                                'No tasks match the filters.',
                                style: TextStyle(
                                    fontSize: 16, color: Colors.black54),
                              ),
                            ),
                          )
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: tasks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        final status = (task.status ?? 'TODO').toString();
                        final statusColor = _statusColor(status);

                        return Card(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TaskDetailsPage(task: task),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor:
                                        statusColor.withOpacity(0.12),
                                    child: Icon(
                                      status == 'DONE'
                                          ? Icons.check
                                          : (status == 'IN_PROGRESS'
                                              ? Icons.autorenew
                                              : Icons.schedule),
                                      color: statusColor,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                task.title ?? '',
                                                style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.w700),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Chip(
                                              backgroundColor:
                                                  statusColor.withOpacity(0.12),
                                              label: Text(
                                                status.replaceAll('_', ' '),
                                                style: TextStyle(
                                                    color: statusColor,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 12),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        if ((task.description ?? '').isNotEmpty)
                                          Text(
                                            task.description ?? '',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                color: Colors.black54),
                                          ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            if (task.dueDate != null) ...[
                                              const Icon(Icons.calendar_today,
                                                  size: 14,
                                                  color: Colors.black45),
                                              const SizedBox(width: 6),
                                              Text(
                                                _formatDueDate(task.dueDate),
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black54),
                                              ),
                                              const SizedBox(width: 12),
                                            ],
                                            if (task.priority != null) ...[
                                              const Icon(Icons.priority_high,
                                                  size: 14,
                                                  color: Colors.black45),
                                              const SizedBox(width: 6),
                                              Text(
                                                task.priority.toString(),
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black54),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  PopupMenuButton<String>(
                                    onSelected: (v) async {
                                      if (v == 'delete') {
                                        final ok = await showDialog<bool>(
                                              context: context,
                                              builder: (c) => AlertDialog(
                                                title:
                                                    const Text('Delete task'),
                                                content: const Text(
                                                    'Are you sure you want to delete this task?'),
                                                actions: [
                                                  TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              c, false),
                                                      child: const Text('No')),
                                                  TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              c, true),
                                                      child: const Text('Yes')),
                                                ],
                                              ),
                                            ) ??
                                            false;
                                        if (!ok) return;
                                        try {
                                          await Provider.of<TaskProvider>(
                                                  context,
                                                  listen: false)
                                              .deleteTask(task.id!);
                                          if (mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                                    content:
                                                        Text('Task deleted')));
                                          }
                                        } catch (e) {
                                          if (mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(SnackBar(
                                                    content: Text(
                                                        'Delete failed: $e')));
                                          }
                                        }
                                      } else if (v == 'mark_done') {
                                        try {
                                          await Provider.of<TaskProvider>(
                                                  context,
                                                  listen: false)
                                              .updateStatus(task.id!, 'DONE');
                                        } catch (_) {}
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(
                                          value: 'mark_done',
                                          child: Text('Mark as Done')),
                                      const PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete',
                                              style: TextStyle(
                                                  color: Colors.red))),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const TaskCreatePage())),
        label: const Text('Create Task'),
        icon: const Icon(Icons.add),
        backgroundColor: const Color(0xFFF6BF11),
        foregroundColor: Colors.black87,
        elevation: 8,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
