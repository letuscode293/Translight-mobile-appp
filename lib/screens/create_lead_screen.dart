import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/lead_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/role_permissions.dart';

class CreateLeadScreen extends StatefulWidget {
  const CreateLeadScreen({super.key});

  @override
  State<CreateLeadScreen> createState() => _CreateLeadScreenState();
}

class _CreateLeadScreenState extends State<CreateLeadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _notesController = TextEditingController();
  String? _selectedStatus;
  String? _selectedSource;
  String? _selectedManualEntryType;
  String? _agentCode;

  final List<String> _statuses = [
    'New',
    'Contacted',
    'In Progress',
    'Converted',
    'Lost'
  ];

  final List<String> _sources = [
    'Website',
    'Referral',
    'Social Media',
    'Manual Entry',
    'Other'
  ];

  final List<String> _manualEntryTypes = [
    'Exhibition',
    'Inbound Call',
    'Other'
  ];

  @override
  void dispose() {
    _customerNameController.dispose();
    _emailController.dispose();
    _contactNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _validateAgentCode(String code) async {
    if (code.isEmpty) {
      setState(() {
        _agentCode = null;
      });
      return;
    }

    // You can add agent code validation here if needed
    setState(() {
      _agentCode = code;
    });
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      final leadProvider = Provider.of<LeadProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final leadData = <String, dynamic>{
        'customer_name': _customerNameController.text.trim(),
        'contact_number': _contactNumberController.text.trim(),
        'email': _emailController.text.trim(),
        'status': _selectedStatus ?? 'New',
        'source': _selectedSource ?? 'Manual Entry',
      };

      if (_selectedSource == 'Manual Entry' && _selectedManualEntryType != null) {
        leadData['manual_entry_type'] = _selectedManualEntryType;
      }

      if (_notesController.text.trim().isNotEmpty) {
        leadData['notes'] = _notesController.text.trim();
      }

      if (_agentCode != null && _agentCode!.isNotEmpty) {
        leadData['referred_by_agent_code'] = _agentCode;
      }

      // Backend automatically handles role-based assignment based on authenticated user:
      // - Sales Manager/Management: assigned to them
      // - Sales Agent: assigned to them
      // - Staff: unassigned (managed by staff)
      // - Manager: can assign to anyone (handled by backend)
      // No need to manually set assignment fields - backend handles it via JWT token

      final success = await leadProvider.createLead(leadData, user: authProvider.currentUser);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lead created successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        // Show appropriate error message based on error code
        String errorMessage = leadProvider.error ?? 'Failed to create lead';
        if (leadProvider.errorCode == 'PERMISSION_DENIED') {
          errorMessage = 'You do not have permission to create leads.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Lead'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _customerNameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter customer name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null &&
                      value.isNotEmpty &&
                      !value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contactNumberController,
                decoration: const InputDecoration(
                  labelText: 'Contact Number *',
                  border: OutlineInputBorder(),
                  hintText: '+233XXXXXXXXX',
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contact number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: _statuses
                    .map((status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedSource,
                decoration: const InputDecoration(
                  labelText: 'Source',
                  border: OutlineInputBorder(),
                ),
                items: _sources
                    .map((source) => DropdownMenuItem(
                          value: source,
                          child: Text(source),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedSource = value;
                    if (value != 'Manual Entry') {
                      _selectedManualEntryType = null;
                    }
                  });
                },
              ),
              if (_selectedSource == 'Manual Entry') ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedManualEntryType,
                  decoration: const InputDecoration(
                    labelText: 'Manual Entry Type',
                    border: OutlineInputBorder(),
                  ),
                  items: _manualEntryTypes
                      .map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedManualEntryType = value;
                    });
                  },
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Referred By Agent Code (Optional)',
                  border: OutlineInputBorder(),
                  hintText: 'TSLA001',
                ),
                onChanged: _validateAgentCode,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 32),
              Consumer<LeadProvider>(
                builder: (context, leadProvider, _) {
                  return ElevatedButton(
                    onPressed: leadProvider.isLoading ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: leadProvider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Create Lead',
                            style: TextStyle(fontSize: 16),
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

