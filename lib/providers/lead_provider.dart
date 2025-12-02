import 'package:flutter/foundation.dart';
import '../models/lead.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../utils/role_permissions.dart';

class LeadProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Lead> _leads = [];
  bool _isLoading = false;
  String? _error;
  String? _errorCode; // Track error codes (PERMISSION_DENIED, etc.)

  List<Lead> get leads => _leads;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get errorCode => _errorCode;

  /// Filter leads based on user role (client-side filtering for public API)
  List<Lead> _filterLeadsByRole(List<Lead> allLeads, User? user) {
    if (user == null) {
      return allLeads; // No user, return all (public API)
    }

    if (user.role == 'Manager') {
      // Manager sees all leads
      return allLeads;
    } else if (user.role == 'Sales Manager' || user.role == 'Management') {
      // Sales Manager/Management see leads assigned to them or created by them
      return allLeads.where((lead) {
        return lead.assignedToSalesManager == user.id || lead.createdBy == user.id;
      }).toList();
    } else if (user.role == 'Sales Agent') {
      // Sales Agent see leads assigned to them or created by them
      return allLeads.where((lead) {
        return lead.assignedToSalesAgent == user.id || lead.createdBy == user.id;
      }).toList();
    } else if (user.role == 'Staff') {
      // Staff see unassigned leads or leads they created
      return allLeads.where((lead) {
        return lead.assignedToSalesManager == null || lead.createdBy == user.id;
      }).toList();
    }

    // Unknown role, return empty list
    return [];
  }

  Future<void> fetchLeads({Map<String, String>? filters, User? user}) async {
    _isLoading = true;
    _error = null;
    _errorCode = null;
    notifyListeners();

    try {
      final result = await _apiService.getLeads(filters: filters);
      
      if (result['success'] == true) {
        final data = result['data'];
        try {
          List<Lead> allLeads;
          
          // Handle new API response structure: data.leads
          if (data is Map && data['leads'] != null) {
            allLeads = (data['leads'] as List)
                .map((json) => Lead.fromJson(json as Map<String, dynamic>))
                .toList();
          } else if (data is List) {
            allLeads = data
                .map((json) => Lead.fromJson(json as Map<String, dynamic>))
                .toList();
          } else if (data is Map && data.containsKey('results')) {
            // Handle paginated response
            allLeads = (data['results'] as List)
                .map((json) => Lead.fromJson(json as Map<String, dynamic>))
                .toList();
          } else {
            print('⚠️ Unexpected data format: ${data.runtimeType}');
            print('📥 Data keys: ${data is Map ? (data as Map).keys.toList() : 'N/A'}');
            _error = 'Unexpected response format from server';
            _isLoading = false;
            notifyListeners();
            return;
          }

          // Filter leads based on user role
          _leads = _filterLeadsByRole(allLeads, user);
          
          _isLoading = false;
          notifyListeners();
        } catch (e, stackTrace) {
          print('💥 Error parsing leads: $e');
          print('📚 Stack trace: $stackTrace');
          print('📥 Data: $data');
          _error = 'Error parsing leads: $e';
          _isLoading = false;
          notifyListeners();
        }
      } else {
        final errorMessage = result['error'] ?? 'Failed to fetch leads';
        _error = errorMessage;
        _errorCode = result['code']; // Capture error code if present
        _isLoading = false;
        notifyListeners();
        
        // If session expired, we might want to notify the auth provider
        if (errorMessage.contains('Session expired') || 
            errorMessage.contains('login again')) {
          print('⚠️ Session expired while fetching leads');
        }
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createLead(Map<String, dynamic> leadData, {User? user}) async {
    _isLoading = true;
    _error = null;
    _errorCode = null;
    notifyListeners();

    try {
      print('📝 LeadProvider: Creating lead...');
      final result = await _apiService.createLead(leadData);
      
      if (result['success'] == true) {
        print('✅ LeadProvider: Lead created successfully');
        // Refresh the list with current filters
        await fetchLeads(user: user);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        final errorMessage = result['error'] ?? 'Failed to create lead';
        _errorCode = result['code']; // Capture error code
        print('❌ LeadProvider: Error creating lead: $errorMessage');
        _error = errorMessage;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      print('💥 LeadProvider: Exception creating lead: $e');
      print('📚 Stack trace: $stackTrace');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateLead(int leadId, Map<String, dynamic> leadData, {User? user}) async {
    _isLoading = true;
    _error = null;
    _errorCode = null;
    notifyListeners();

    try {
      final result = await _apiService.updateLead(leadId, leadData);
      
      if (result['success'] == true) {
        await fetchLeads(user: user); // Refresh the list
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = result['error'] ?? 'Failed to update lead';
        _errorCode = result['code']; // Capture error code (e.g., PERMISSION_DENIED)
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Transfer lead with permission checking
  Future<bool> transferLead(int leadId, int salesManagerId, {User? user}) async {
    _isLoading = true;
    _error = null;
    _errorCode = null;
    notifyListeners();

    try {
      final result = await _apiService.transferLead(leadId, salesManagerId);
      
      if (result['success'] == true) {
        await fetchLeads(user: user); // Refresh the list
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = result['error'] ?? 'Failed to transfer lead';
        _errorCode = result['code']; // Capture error code (PERMISSION_DENIED, BAD_REQUEST)
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<Lead?> getLeadDetails(int leadId) async {
    // First, check if the lead is already in the loaded leads list
    try {
      final existingLead = _leads.firstWhere(
        (lead) => lead.id == leadId,
      );
      // If found in cache, return it immediately
      print('✅ Lead $leadId found in cache');
      return existingLead;
    } catch (e) {
      // Lead not in cache, fetch from API
      print('📡 Lead $leadId not in cache, fetching from API...');
    }
    
    // If not in cache, fetch from API
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.getLeadDetails(leadId);
      
      if (result['success'] == true) {
        final lead = Lead.fromJson(result['data']);
        // Add to cache if not already there
        if (!_leads.any((l) => l.id == lead.id)) {
          _leads.add(lead);
        }
        _isLoading = false;
        notifyListeners();
        return lead;
      } else {
        _error = result['error'] ?? 'Failed to fetch lead details';
        _isLoading = false;
        notifyListeners();
        return null;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

