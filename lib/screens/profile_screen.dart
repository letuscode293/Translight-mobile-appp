import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'statistics_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _statistics;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    try {
      final apiService = ApiService();
      final result = await apiService.getUserStatistics(user.id);
      if (result['success'] == true && mounted) {
        setState(() {
          _statistics = result['data'];
        });
      }
    } catch (e) {
      // Handle error silently or show a message
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: Text(
                      user.fullName[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: 40,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user.email,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 8),
                    Chip(
                      label: Text(
                        user.role,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileSection(
                    title: 'Personal Information',
                    children: [
                      if (user.phoneNumber != null)
                        _ProfileItem(
                          icon: Icons.phone,
                          label: 'Phone',
                          value: user.phoneNumber!,
                        ),
                      if (user.agentCode != null)
                        _ProfileItem(
                          icon: Icons.badge,
                          label: 'Agent Code',
                          value: user.agentCode!,
                        ),
                      if (user.dateJoined != null)
                        _ProfileItem(
                          icon: Icons.calendar_today,
                          label: 'Joined',
                          value: DateFormat('MMM d, y').format(user.dateJoined!),
                        ),
                      if (user.lastLogin != null)
                        _ProfileItem(
                          icon: Icons.access_time,
                          label: 'Last Login',
                          value: DateFormat('MMM d, y h:mm a')
                              .format(user.lastLogin!),
                        ),
                    ],
                  ),
                  if (_statistics != null) ...[
                    const SizedBox(height: 16),
                    _ProfileSection(
                      title: 'Statistics',
                      children: [
                        if (_statistics!['statistics'] != null) ...[
                          if (_statistics!['statistics']['leads'] != null)
                            _StatCard(
                              title: 'Total Leads',
                              value: _statistics!['statistics']['leads']['total']
                                  .toString(),
                              icon: Icons.people,
                            ),
                          if (_statistics!['statistics']['leads'] != null)
                            _StatCard(
                              title: 'Converted',
                              value: _statistics!['statistics']['leads']
                                      ['converted']
                                  .toString(),
                              icon: Icons.check_circle,
                              color: Colors.green,
                            ),
                          if (_statistics!['statistics']['referrals'] != null)
                            _StatCard(
                              title: 'Referrals',
                              value: _statistics!['statistics']['referrals']
                                      ['total_by_code']
                                  .toString(),
                              icon: Icons.share,
                              color: Colors.blue,
                            ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StatisticsScreen(userId: user.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.bar_chart),
                        label: const Text('View Full Statistics'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _ProfileSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color?.withValues(alpha: 0.1) ?? Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: color ?? Colors.grey[700], size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color ?? Colors.grey[900],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

