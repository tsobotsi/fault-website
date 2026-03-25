import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/background_shell.dart';
import '../widgets/glass_card.dart';
import 'fault_list_screen.dart';
import 'home_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  void _openFilteredList(BuildContext context, String filter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FaultListScreen(initialFilter: filter),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return BackgroundShell(
      title: 'Admin Dashboard',
      actions: [
        IconButton(
          onPressed: () async {
            await authService.logout();
            if (!context.mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (route) => false,
            );
          },
          icon: const Icon(Icons.logout),
        ),
      ],
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('faults').snapshots(),
        builder: (context, snapshot) {
          final docs = snapshot.data?.docs ?? [];

          final total = docs.length;
          final newCount = docs.where((d) {
            final data = d.data() as Map<String, dynamic>;
            return (data['status'] ?? 'new') == 'new';
          }).length;

          final inProgressCount = docs.where((d) {
            final data = d.data() as Map<String, dynamic>;
            return (data['status'] ?? '') == 'in progress';
          }).length;

          final resolvedCount = docs.where((d) {
            final data = d.data() as Map<String, dynamic>;
            return (data['status'] ?? '') == 'resolved';
          }).length;

          return SizedBox(
            width: 760,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassCard(
                  width: 760,
                  child: Column(
                    children: const [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: Colors.white24,
                        child: Icon(
                          Icons.admin_panel_settings,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'Manage Reported Faults',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.2,
                  children: [
                    _DashboardCountCard(
                      title: 'Total Faults',
                      count: total.toString(),
                      icon: Icons.assignment,
                      onTap: () => _openFilteredList(context, 'all'),
                    ),
                    _DashboardCountCard(
                      title: 'New',
                      count: newCount.toString(),
                      icon: Icons.fiber_new,
                      onTap: () => _openFilteredList(context, 'new'),
                    ),
                    _DashboardCountCard(
                      title: 'In Progress',
                      count: inProgressCount.toString(),
                      icon: Icons.pending_actions,
                      onTap: () => _openFilteredList(context, 'in progress'),
                    ),
                    _DashboardCountCard(
                      title: 'Resolved',
                      count: resolvedCount.toString(),
                      icon: Icons.check_circle,
                      onTap: () => _openFilteredList(context, 'resolved'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FaultListScreen(
                            initialFilter: 'all',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.list_alt),
                    label: const Text('View Submitted Faults'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardCountCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final VoidCallback onTap;

  const _DashboardCountCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const Spacer(),
            Text(
              count,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}