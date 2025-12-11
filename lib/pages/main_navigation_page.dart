import 'package:flutter/material.dart';
import 'package:vcard_project/pages/people/contact_list.dart';
import 'package:vcard_project/pages/task/task_list_page.dart';
import 'package:vcard_project/pages/people/form_page.dart';
import 'package:vcard_project/models/contact_model.dart';

class MainNavigationPage extends StatefulWidget {
  static const String routeName = "/";

  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _index = 0;

  void _openAddContact() {
    final emptyContact = ContactModel(
      name: "",
      mobile: "",
      email: "",
      address: "",
      company: "",
      designation: "",
      website: "",
      image: "",
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormPage(contactModel: emptyContact)),
    );
  }

  Future<void> _openPeople() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
    setState(() => _index = 0);
  }

  Future<void> _openTasks() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TaskListPage()),
    );
    setState(() => _index = 0);
  }

  Widget _buildDashboard(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF6B46C1), Color(0xFF9F8BF8)],
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 20,
                          offset: Offset(0, 8))
                    ],
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text('Welcome back',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500)),
                              SizedBox(height: 6),
                              Text('Manage contacts & tasks — fast, simple',
                                  style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400)),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.person, color: Color(0xFF6B46C1)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Material(
              elevation: 3,
              borderRadius: BorderRadius.circular(12),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search people or tasks',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _DashboardCard(
                    title: 'People',
                    subtitle: 'View & manage contacts',
                    icon: Icons.people_alt_rounded,
                    color: const Color(0xFF6B46C1),
                    onTap: _openPeople,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DashboardCard(
                    title: 'Tasks',
                    subtitle: 'Create & track tasks',
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF9F8BF8),
                    onTap: _openTasks,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      extendBody: true,
      appBar: AppBar(
        title: const Text('Welcome'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
      ),
      body: _buildDashboard(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddContact,
        backgroundColor: const Color(0xFFF6BF11),
        icon: const Icon(Icons.add, color: Colors.black87),
        label: const Text('Add Contact', style: TextStyle(color: Colors.black87)),
        elevation: 8,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: SizedBox(
        height: 84,
        child: Material(
          elevation: 8,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              gradient: LinearGradient(
                colors: [Color(0xFFFFFFFF), Color(0xFFF7F9FF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _index = 1);
                      _openPeople();
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline,
                            color: _index == 1 ? const Color(0xFF6B46C1) : Colors.black54),
                        const SizedBox(height: 6),
                        Text('People',
                            style: TextStyle(
                                color: _index == 1 ? const Color(0xFF6B46C1) : Colors.black54)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 120),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _index = 2);
                      _openTasks();
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            color: _index == 2 ? const Color(0xFF6B46C1) : Colors.black54),
                        const SizedBox(height: 6),
                        Text('Tasks',
                            style: TextStyle(
                                color: _index == 2 ? const Color(0xFF6B46C1) : Colors.black54)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 110,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))
          ],
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(12),
              child: Icon(icon, size: 28, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black26),
          ],
        ),
      ),
    );
  }
}
