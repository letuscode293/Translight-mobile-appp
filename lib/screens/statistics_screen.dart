import 'package:flutter/material.dart';
import '../services/api_service.dart';

class StatisticsScreen extends StatefulWidget {
  final int userId;

  const StatisticsScreen({super.key, required this.userId});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Map<String, dynamic>? _statistics;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      final apiService = ApiService();
      final result = await apiService.getUserStatistics(widget.userId);
      if (result['success'] == true && mounted) {
        setState(() {
          _statistics = result['data'];
          _loading = false;
        });
      } else {
        setState(() {
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Statistics')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_statistics == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Statistics')),
        body: const Center(child: Text('Failed to load statistics')),
      );
    }

    final stats = _statistics!['statistics'] ?? {};
    final leads = stats['leads'] ?? {};
    final referrals = stats['referrals'] ?? {};
    final commissions = stats['commissions'] ?? {};
    final performance = stats['performance'] ?? {};

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatSection(
              title: 'Leads',
              children: [
                _StatItem('Total Leads', leads['total']?.toString() ?? '0'),
                _StatItem('New', leads['new']?.toString() ?? '0'),
                _StatItem('Contacted', leads['contacted']?.toString() ?? '0'),
                _StatItem('In Progress', leads['in_progress']?.toString() ?? '0'),
                _StatItem('Converted', leads['converted']?.toString() ?? '0'),
                _StatItem('Lost', leads['lost']?.toString() ?? '0'),
              ],
            ),
            const SizedBox(height: 16),
            _StatSection(
              title: 'Referrals',
              children: [
                _StatItem('Total Referrals', referrals['total_by_code']?.toString() ?? '0'),
                _StatItem('Converted', referrals['converted']?.toString() ?? '0'),
                _StatItem(
                  'Conversion Rate',
                  referrals['conversion_rate'] != null
                      ? '${referrals['conversion_rate']}%'
                      : '0%',
                ),
              ],
            ),
            if (commissions.isNotEmpty) ...[
              const SizedBox(height: 16),
              _StatSection(
                title: 'Commissions',
                children: [
                  _StatItem(
                    'Total Earned',
                    commissions['total_earned'] != null
                        ? '\$${commissions['total_earned']}'
                        : '\$0',
                  ),
                  _StatItem(
                    'Pending',
                    commissions['pending'] != null
                        ? '\$${commissions['pending']}'
                        : '\$0',
                  ),
                  _StatItem(
                    'Paid',
                    commissions['paid'] != null
                        ? '\$${commissions['paid']}'
                        : '\$0',
                  ),
                ],
              ),
            ],
            if (performance.isNotEmpty) ...[
              const SizedBox(height: 16),
              _StatSection(
                title: 'Performance',
                children: [
                  _StatItem(
                    'Conversion Rate',
                    performance['conversion_rate'] != null
                        ? '${performance['conversion_rate']}%'
                        : '0%',
                  ),
                  _StatItem(
                    'Average Lead Value',
                    performance['average_lead_value'] != null
                        ? '\$${performance['average_lead_value']}'
                        : '\$0',
                  ),
                  _StatItem(
                    'Total Lead Value',
                    performance['total_lead_value'] != null
                        ? '\$${performance['total_lead_value']}'
                        : '\$0',
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _StatSection({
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
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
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

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}



