import '../models/user.dart';
import '../models/lead.dart' show Lead;

/// Comprehensive role-based permission system for BrightLeads CRM
/// Based on the API Access Control & User-Level Permissions Documentation
class RolePermissions {
  // ============================================================================
  // USER MANAGEMENT PERMISSIONS
  // ============================================================================
  
  /// Only Manager can view all users
  static bool canViewAllUsers(User user) {
    return user.role == 'Manager';
  }

  /// Only Manager can create users
  static bool canCreateUsers(User user) {
    return user.role == 'Manager';
  }

  /// Only Manager can edit users
  static bool canEditUsers(User user) {
    return user.role == 'Manager';
  }

  /// Only Manager can delete users
  static bool canDeleteUsers(User user) {
    return user.role == 'Manager';
  }

  // ============================================================================
  // LEAD VIEWING PERMISSIONS
  // ============================================================================
  
  /// Manager can view ALL leads
  static bool canViewAllLeads(User user) {
    return user.role == 'Manager';
  }

  /// Sales Manager and Management can view leads assigned to them or created by them
  static bool canViewTeamLeads(User user) {
    return user.role == 'Sales Manager' || user.role == 'Management';
  }

  /// Sales Agent can view leads assigned to them or created by them
  static bool canViewAssignedLeads(User user) {
    return user.role == 'Sales Agent';
  }

  /// Staff can view unassigned leads or leads they created
  static bool canViewUnassignedLeads(User user) {
    return user.role == 'Staff';
  }

  /// Check if user can view a specific lead based on ownership
  static bool canViewLead(User user, Lead lead) {
    if (user.role == 'Manager') {
      return true; // Manager can view all leads
    } else if (user.role == 'Sales Manager' || user.role == 'Management') {
      return lead.assignedToSalesManager == user.id || lead.createdBy == user.id;
    } else if (user.role == 'Sales Agent') {
      return lead.assignedToSalesAgent == user.id || lead.createdBy == user.id;
    } else if (user.role == 'Staff') {
      return (lead.assignedToSalesManager == null) || lead.createdBy == user.id;
    }
    return false;
  }

  // ============================================================================
  // LEAD CREATION PERMISSIONS
  // ============================================================================
  
  /// All roles can create leads
  static bool canCreateLeads(User user) {
    return true;
  }

  // ============================================================================
  // LEAD EDITING PERMISSIONS
  // ============================================================================
  
  /// Check if user can edit a specific lead
  static bool canEditLead(User user, Lead lead) {
    if (user.role == 'Manager') {
      return true; // Manager can edit all leads
    } else if (user.role == 'Sales Manager' || user.role == 'Management') {
      // Can edit leads assigned to them or created by them
      return lead.assignedToSalesManager == user.id || lead.createdBy == user.id;
    } else if (user.role == 'Sales Agent') {
      // Can edit leads assigned to them or created by them
      return lead.assignedToSalesAgent == user.id || lead.createdBy == user.id;
    } else if (user.role == 'Staff') {
      // Can edit unassigned leads or leads they created
      return (lead.assignedToSalesManager == null) || lead.createdBy == user.id;
    }
    return false;
  }

  // ============================================================================
  // LEAD DELETION PERMISSIONS
  // ============================================================================
  
  /// Check if user can delete a specific lead
  static bool canDeleteLead(User user, Lead lead) {
    if (user.role == 'Manager') {
      return true; // Manager can delete all leads
    } else if (user.role == 'Sales Manager' || user.role == 'Management') {
      // Can delete leads assigned to them or created by them
      return lead.assignedToSalesManager == user.id || lead.createdBy == user.id;
    } else if (user.role == 'Sales Agent') {
      // Can delete leads assigned to them or created by them
      return lead.assignedToSalesAgent == user.id || lead.createdBy == user.id;
    }
    // Staff cannot delete leads
    return false;
  }

  // ============================================================================
  // LEAD TRANSFER PERMISSIONS
  // ============================================================================
  
  /// Check if user can transfer leads (general permission)
  static bool canTransferLeads(User user) {
    return ['Staff', 'Sales Agent', 'Manager', 'Sales Manager', 'Management']
        .contains(user.role);
  }

  /// Check if user can transfer a specific lead
  static bool canTransferLead(User user, Lead lead) {
    if (!canTransferLeads(user)) {
      return false;
    }

    if (user.role == 'Manager') {
      return true; // Manager can transfer any lead
    } else if (user.role == 'Staff') {
      // Staff can only transfer unassigned leads or leads they created
      return (lead.assignedToSalesManager == null) || lead.createdBy == user.id;
    } else if (user.role == 'Sales Agent') {
      // Sales Agents can only transfer leads assigned to them
      return lead.assignedToSalesAgent == user.id;
    } else if (user.role == 'Sales Manager' || user.role == 'Management') {
      // Sales Managers can only transfer leads assigned to them
      return lead.assignedToSalesManager == user.id;
    }
    return false;
  }

  // ============================================================================
  // LEAD ASSIGNMENT PERMISSIONS
  // ============================================================================
  
  /// Only Manager, Sales Manager, and Management can assign leads
  static bool canAssignLeads(User user) {
    return user.role == 'Manager' || 
           user.role == 'Sales Manager' || 
           user.role == 'Management';
  }

  // ============================================================================
  // STATISTICS & REPORTS PERMISSIONS
  // ============================================================================
  
  /// All roles can view their own statistics
  static bool canViewStatistics(User user) {
    return true;
  }

  /// Sales Manager, Management, and Manager can view team statistics
  static bool canViewTeamStatistics(User user) {
    return user.role == 'Sales Manager' || 
           user.role == 'Management' || 
           user.role == 'Manager';
  }

  /// Only Manager can view all statistics
  static bool canViewAllStatistics(User user) {
    return user.role == 'Manager';
  }

  // ============================================================================
  // COMMISSION PERMISSIONS
  // ============================================================================
  
  /// Manager and Management can manage commissions
  static bool canManageCommissions(User user) {
    return user.role == 'Manager' || user.role == 'Management';
  }

  /// All roles can view their own commissions
  static bool canViewOwnCommissions(User user) {
    return true;
  }

  // ============================================================================
  // UTILITY METHODS
  // ============================================================================
  
  /// Get role display name
  static String getRoleDisplayName(String role) {
    switch (role) {
      case 'Manager':
        return 'Manager';
      case 'Sales Manager':
        return 'Sales Manager';
      case 'Sales Agent':
        return 'Sales Agent';
      case 'Management':
        return 'Management';
      case 'Staff':
        return 'Staff';
      default:
        return role;
    }
  }

  /// Get role hierarchy level (higher number = more permissions)
  static int getRoleLevel(String role) {
    switch (role) {
      case 'Manager':
        return 5;
      case 'Management':
        return 4;
      case 'Sales Manager':
        return 3;
      case 'Sales Agent':
        return 2;
      case 'Staff':
        return 1;
      default:
        return 0;
    }
  }

  /// Check if user has higher or equal role level
  static bool hasRoleLevelOrHigher(User user, String requiredRole) {
    return getRoleLevel(user.role) >= getRoleLevel(requiredRole);
  }

  /// Get list of roles that can perform an action
  static List<String> getRolesForAction(String action) {
    switch (action) {
      case 'view_all_users':
        return ['Manager'];
      case 'create_users':
        return ['Manager'];
      case 'edit_users':
        return ['Manager'];
      case 'delete_users':
        return ['Manager'];
      case 'view_all_leads':
        return ['Manager'];
      case 'assign_leads':
        return ['Manager', 'Sales Manager', 'Management'];
      case 'transfer_leads':
        return ['Staff', 'Sales Agent', 'Manager', 'Sales Manager', 'Management'];
      case 'delete_leads':
        return ['Manager', 'Sales Manager', 'Management', 'Sales Agent'];
      case 'manage_commissions':
        return ['Manager', 'Management'];
      default:
        return [];
    }
  }

  /// Check if user role is in the allowed list
  static bool hasPermission(User user, List<String> allowedRoles) {
    return allowedRoles.contains(user.role);
  }
}
