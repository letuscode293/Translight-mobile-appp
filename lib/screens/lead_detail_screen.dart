import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/lead_provider.dart';
import '../providers/auth_provider.dart';
import '../models/lead.dart';
import '../utils/role_permissions.dart';
import 'edit_lead_screen.dart';

class LeadDetailScreen extends StatefulWidget {
  final int leadId;

  const LeadDetailScreen({super.key, required this.leadId});

  @override
  State<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends State<LeadDetailScreen> {
  Lead? _lead;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLead();
    });
  }

  Future<void> _loadLead() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final leadProvider = Provider.of<LeadProvider>(context, listen: false);
      final lead = await leadProvider.getLeadDetails(widget.leadId);
      
      if (mounted) {
        setState(() {
          _lead = lead;
          _isLoading = false;
          if (lead == null) {
            _error = leadProvider.error ?? 'Lead not found';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'New':
        return const Color(0xFF2196F3); // Blue
      case 'Contacted':
        return const Color(0xFFFF9800); // Orange
      case 'In Progress':
        return const Color(0xFF9C27B0); // Purple
      case 'Converted':
        return const Color(0xFF4CAF50); // Green
      case 'Lost':
        return const Color(0xFFF44336); // Red
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _lead == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lead Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_lead == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lead Details')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red[300],
              ),
              const SizedBox(height: 16),
              Text(
                _error ?? 'Lead not found',
                style: TextStyle(color: Colors.red[300]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _loadLead();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_lead!.fullName),
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              final user = authProvider.currentUser;
              if (user != null && RolePermissions.canEditLead(user, _lead!)) {
                return IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditLeadScreen(lead: _lead!),
                      ),
                    ).then((_) => _loadLead());
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section with gradient
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _getStatusColor(_lead!.status).withOpacity(0.8),
                    _getStatusColor(_lead!.status).withOpacity(0.6),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      // Avatar
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            _lead!.fullName[0].toUpperCase(),
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(_lead!.status),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Name
                      Text(
                        _lead!.fullName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
                        ),
                        child: Text(
                          _lead!.status?.toUpperCase() ?? 'UNKNOWN',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            // Content section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailSection(
                    title: 'Contact Information',
                    children: [
                      if (_lead!.email != null)
                        _DetailItem(
                          icon: Icons.email,
                          label: 'Email',
                          value: _lead!.email!,
                        ),
                      _DetailItem(
                        icon: Icons.phone,
                        label: 'Contact Number',
                        value: _lead!.contactNumber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _DetailSection(
                    title: 'Lead Information',
                    children: [
                      if (_lead!.source != null)
                        _DetailItem(
                          icon: Icons.public,
                          label: 'Source',
                          value: _lead!.source!,
                        ),
                      if (_lead!.manualEntryType != null)
                        _DetailItem(
                          icon: Icons.category,
                          label: 'Manual Entry Type',
                          value: _lead!.manualEntryType!,
                        ),
                      if (_lead!.referredByAgentCode != null)
                        _DetailItem(
                          icon: Icons.badge,
                          label: 'Referred By Agent Code',
                          value: _lead!.referredByAgentCode!,
                        ),
                      if (_lead!.assignedToSalesManagerName != null)
                        _DetailItem(
                          icon: Icons.person,
                          label: 'Sales Manager',
                          value: _lead!.assignedToSalesManagerName!,
                        ),
                      if (_lead!.assignedToSalesAgentName != null)
                        _DetailItem(
                          icon: Icons.person_outline,
                          label: 'Sales Agent',
                          value: _lead!.assignedToSalesAgentName!,
                        ),
                      if (_lead!.soldPackageName != null)
                        _DetailItem(
                          icon: Icons.shopping_bag,
                          label: 'Sold Package',
                          value: _lead!.soldPackageName!,
                        ),
                      if (_lead!.packagePrice != null)
                        _DetailItem(
                          icon: Icons.attach_money,
                          label: 'Package Price',
                          value: '\$${_lead!.packagePrice!.toStringAsFixed(2)}',
                        ),
                    ],
                  ),
                  if (_lead!.notes != null && _lead!.notes!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _DetailSection(
                      title: 'Notes',
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Text(
                            _lead!.notes!,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey[800],
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  _DetailSection(
                    title: 'Timeline',
                    children: [
                      if (_lead!.createdAt != null)
                        _DetailItem(
                          icon: Icons.calendar_today,
                          label: 'Created',
                          value: DateFormat('MMM d, y h:mm a')
                              .format(_lead!.createdAt!),
                        ),
                      if (_lead!.updatedAt != null)
                        _DetailItem(
                          icon: Icons.update,
                          label: 'Last Updated',
                          value: DateFormat('MMM d, y h:mm a')
                              .format(_lead!.updatedAt!),
                        ),
                    ],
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

class _DetailSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1A1A),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1A1A1A),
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

