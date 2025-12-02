import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/lead_provider.dart';
import '../providers/auth_provider.dart';
import '../models/lead.dart';
import '../utils/role_permissions.dart';
import 'lead_detail_screen.dart';
import 'create_lead_screen.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  String _selectedStatus = 'all';
  String _selectedSource = 'all';
  String _sortBy = 'created_at'; // created_at, customer_name, status
  bool _sortAscending = false; // Newest first
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser;
      // Pass user to fetchLeads for role-based filtering
      Provider.of<LeadProvider>(context, listen: false).fetchLeads(user: user);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    final filters = <String, String>{};
    
    if (_selectedStatus != 'all') {
      filters['status'] = _selectedStatus;
    }
    if (_selectedSource != 'all') {
      filters['source'] = _selectedSource;
    }
    if (_searchQuery.isNotEmpty) {
      filters['search'] = _searchQuery;
    }
    
    Provider.of<LeadProvider>(context, listen: false)
        .fetchLeads(filters: filters.isEmpty ? null : filters, user: user);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leads'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => _SortOptionsSheet(
                  sortBy: _sortBy,
                  sortAscending: _sortAscending,
                  onSortChanged: (sortBy, ascending) {
                    setState(() {
                      _sortBy = sortBy;
                      _sortAscending = ascending;
                    });
                    Navigator.pop(context);
                    _applyFilters();
                  },
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => _FilterOptionsSheet(
                  selectedStatus: _selectedStatus,
                  selectedSource: _selectedSource,
                  onStatusChanged: (status) {
                    setState(() {
                      _selectedStatus = status;
                    });
                    Navigator.pop(context);
                    _applyFilters();
                  },
                  onSourceChanged: (source) {
                    setState(() {
                      _selectedSource = source;
                    });
                    Navigator.pop(context);
                    _applyFilters();
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            margin: const EdgeInsets.all(16.0),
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
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, email, or phone...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: Colors.grey[600]),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _searchController.clear();
                          });
                          _applyFilters();
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              onSubmitted: (_) => _applyFilters(),
            ),
          ),
          // Active filters display
          if (_selectedStatus != 'all' || _selectedSource != 'all' || _searchQuery.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16.0),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_selectedStatus != 'all')
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Status: $_selectedStatus',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedStatus = 'all';
                              });
                              _applyFilters();
                            },
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_selectedSource != 'all')
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Source: $_selectedSource',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedSource = 'all';
                              });
                              _applyFilters();
                            },
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_searchQuery.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Search: $_searchQuery',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _searchQuery = '';
                                _searchController.clear();
                              });
                              _applyFilters();
                            },
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: Consumer<LeadProvider>(
              builder: (context, leadProvider, _) {
                // Sort leads based on selected sort option
                List<Lead> displayedLeads = List.from(leadProvider.leads);
                displayedLeads.sort((a, b) {
                  int comparison = 0;
                  switch (_sortBy) {
                    case 'customer_name':
                      comparison = a.fullName.compareTo(b.fullName);
                      break;
                    case 'status':
                      comparison = (a.status ?? '').compareTo(b.status ?? '');
                      break;
                    case 'created_at':
                    default:
                      if (a.createdAt != null && b.createdAt != null) {
                        comparison = a.createdAt!.compareTo(b.createdAt!);
                      } else if (a.createdAt != null) {
                        comparison = 1;
                      } else if (b.createdAt != null) {
                        comparison = -1;
                      }
                      break;
                  }
                  return _sortAscending ? comparison : -comparison;
                });
                if (leadProvider.isLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading leads...',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (leadProvider.error != null) {
                  return Center(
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
                          leadProvider.error!,
                          style: TextStyle(color: Colors.red[300]),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            leadProvider.clearError();
                            _applyFilters();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (displayedLeads.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.people_outline,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No leads found',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchQuery.isNotEmpty || _selectedStatus != 'all' || _selectedSource != 'all'
                              ? 'Try adjusting your filters'
                              : 'Start by creating your first lead',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    _applyFilters();
                  },
                  child: ListView.builder(
                    itemCount: displayedLeads.length,
                    itemBuilder: (context, index) {
                      final lead = displayedLeads[index];
                      return _LeadCard(lead: lead);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.currentUser;
          if (user != null && RolePermissions.canCreateLeads(user)) {
            return FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateLeadScreen(),
                  ),
                );
                if (!mounted) return;
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                _applyFilters();
              },
              child: const Icon(Icons.add),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _LeadCard extends StatelessWidget {
  final Lead lead;

  const _LeadCard({required this.lead});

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
    final statusColor = _getStatusColor(lead.status);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LeadDetailScreen(leadId: lead.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Avatar with status indicator
                Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          lead.fullName[0].toUpperCase(),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                // Lead information
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead.fullName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (lead.email != null) ...[
                        Row(
                          children: [
                            Icon(Icons.email_outlined, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                lead.email!,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[700],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],
                      if (lead.contactNumber.isNotEmpty) ...[
                        Row(
                          children: [
                            Icon(Icons.phone_outlined, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              lead.contactNumber,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              lead.status ?? 'Unknown',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ),
                          if (lead.createdAt != null) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.calendar_today, size: 12, color: Colors.grey[500]),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('MMM d').format(lead.createdAt!),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                // Chevron icon
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Filter Options Bottom Sheet
class _FilterOptionsSheet extends StatelessWidget {
  final String selectedStatus;
  final String selectedSource;
  final Function(String) onStatusChanged;
  final Function(String) onSourceChanged;

  const _FilterOptionsSheet({
    required this.selectedStatus,
    required this.selectedSource,
    required this.onStatusChanged,
    required this.onSourceChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter Options',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            spacing: 8,
            children: [
              _FilterChip(
                label: 'All',
                selected: selectedStatus == 'all',
                onSelected: () => onStatusChanged('all'),
              ),
              _FilterChip(
                label: 'New',
                selected: selectedStatus == 'New',
                onSelected: () => onStatusChanged('New'),
              ),
              _FilterChip(
                label: 'Contacted',
                selected: selectedStatus == 'Contacted',
                onSelected: () => onStatusChanged('Contacted'),
              ),
              _FilterChip(
                label: 'In Progress',
                selected: selectedStatus == 'In Progress',
                onSelected: () => onStatusChanged('In Progress'),
              ),
              _FilterChip(
                label: 'Converted',
                selected: selectedStatus == 'Converted',
                onSelected: () => onStatusChanged('Converted'),
              ),
              _FilterChip(
                label: 'Lost',
                selected: selectedStatus == 'Lost',
                onSelected: () => onStatusChanged('Lost'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Source:', style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            spacing: 8,
            children: [
              _FilterChip(
                label: 'All',
                selected: selectedSource == 'all',
                onSelected: () => onSourceChanged('all'),
              ),
              _FilterChip(
                label: 'Website',
                selected: selectedSource == 'Website',
                onSelected: () => onSourceChanged('Website'),
              ),
              _FilterChip(
                label: 'Referral',
                selected: selectedSource == 'Referral',
                onSelected: () => onSourceChanged('Referral'),
              ),
              _FilterChip(
                label: 'Social Media',
                selected: selectedSource == 'Social Media',
                onSelected: () => onSourceChanged('Social Media'),
              ),
              _FilterChip(
                label: 'Manual Entry',
                selected: selectedSource == 'Manual Entry',
                onSelected: () => onSourceChanged('Manual Entry'),
              ),
              _FilterChip(
                label: 'Other',
                selected: selectedSource == 'Other',
                onSelected: () => onSourceChanged('Other'),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// Sort Options Bottom Sheet
class _SortOptionsSheet extends StatelessWidget {
  final String sortBy;
  final bool sortAscending;
  final Function(String, bool) onSortChanged;

  const _SortOptionsSheet({
    required this.sortBy,
    required this.sortAscending,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sort By',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          RadioListTile<String>(
            title: const Text('Date Created'),
            subtitle: const Text('Newest/Oldest first'),
            value: 'created_at',
            groupValue: sortBy,
            onChanged: (value) {
              if (value != null) {
                onSortChanged(value, sortAscending);
              }
            },
          ),
          RadioListTile<String>(
            title: const Text('Customer Name'),
            subtitle: const Text('A-Z / Z-A'),
            value: 'customer_name',
            groupValue: sortBy,
            onChanged: (value) {
              if (value != null) {
                onSortChanged(value, sortAscending);
              }
            },
          ),
          RadioListTile<String>(
            title: const Text('Status'),
            subtitle: const Text('Status order'),
            value: 'status',
            groupValue: sortBy,
            onChanged: (value) {
              if (value != null) {
                onSortChanged(value, sortAscending);
              }
            },
          ),
          const Divider(),
          SwitchListTile(
            title: Text(sortAscending ? 'Ascending' : 'Descending'),
            subtitle: Text(sortBy == 'created_at'
                ? (sortAscending ? 'Oldest first' : 'Newest first')
                : (sortAscending ? 'A-Z' : 'Z-A')),
            value: sortAscending,
            onChanged: (value) {
              onSortChanged(sortBy, value);
            },
          ),
        ],
      ),
    );
  }
}

// Filter Chip Widget
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: Theme.of(context).primaryColor.withOpacity(0.3),
      checkmarkColor: Theme.of(context).primaryColor,
    );
  }
}
