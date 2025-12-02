class Lead {
  final int id;
  final String customerName;
  final String? email;
  final String contactNumber;
  final String? status;
  final String? source;
  final String? manualEntryType;
  final String? notes;
  final int? assignedToSalesManager;
  final String? assignedToSalesManagerName;
  final int? assignedToSalesAgent;
  final String? assignedToSalesAgentName;
  final String? referredByAgentCode;
  final int? createdBy;
  final String? createdByName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? soldPackage;
  final String? soldPackageName;
  final double? packagePrice;

  Lead({
    required this.id,
    required this.customerName,
    this.email,
    required this.contactNumber,
    this.status,
    this.source,
    this.manualEntryType,
    this.notes,
    this.assignedToSalesManager,
    this.assignedToSalesManagerName,
    this.assignedToSalesAgent,
    this.assignedToSalesAgentName,
    this.referredByAgentCode,
    this.createdBy,
    this.createdByName,
    this.createdAt,
    this.updatedAt,
    this.soldPackage,
    this.soldPackageName,
    this.packagePrice,
  });

  String get fullName => customerName;

  // For backward compatibility
  String? get firstName => null;
  String? get lastName => null;
  String? get phoneNumber => contactNumber;
  int? get assignedTo => assignedToSalesAgent ?? assignedToSalesManager;
  String? get assignedToName => assignedToSalesAgentName ?? assignedToSalesManagerName;
  String? get agentCode => referredByAgentCode;

  factory Lead.fromJson(Map<String, dynamic> json) {
    // Handle nested objects from new API structure
    final assignedToSalesManager = json['assigned_to_sales_manager'];
    final assignedToSalesAgent = json['assigned_to_sales_agent'];
    final soldPackageObj = json['sold_package'];
    
    return Lead(
      id: json['id'] as int,
      customerName: json['customer_name'] as String? ?? '',
      email: json['email'] as String?,
      contactNumber: json['contact_number'] as String? ?? '',
      status: json['status'] as String?,
      source: json['source'] as String?,
      manualEntryType: json['manual_entry_type'] as String?,
      notes: json['notes'] as String?,
      assignedToSalesManager: assignedToSalesManager is Map
          ? assignedToSalesManager['id'] as int?
          : assignedToSalesManager as int?,
      assignedToSalesManagerName: assignedToSalesManager is Map
          ? assignedToSalesManager['name'] as String?
          : json['assigned_to_sales_manager_name'] as String?,
      assignedToSalesAgent: assignedToSalesAgent is Map
          ? assignedToSalesAgent['id'] as int?
          : assignedToSalesAgent as int?,
      assignedToSalesAgentName: assignedToSalesAgent is Map
          ? assignedToSalesAgent['name'] as String?
          : json['assigned_to_sales_agent_name'] as String?,
      referredByAgentCode: json['referred_by_agent_code'] as String?,
      createdBy: json['created_by'] as int?,
      createdByName: json['created_by_name'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      soldPackage: soldPackageObj is Map
          ? soldPackageObj['id'] as int?
          : soldPackageObj as int?,
      soldPackageName: soldPackageObj is Map
          ? soldPackageObj['name'] as String?
          : json['sold_package_name'] as String?,
      packagePrice: json['package_price'] != null
          ? (json['package_price'] as num).toDouble()
          : (soldPackageObj is Map && soldPackageObj['price'] != null)
              ? (soldPackageObj['price'] as num).toDouble()
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_name': customerName,
      'email': email,
      'contact_number': contactNumber,
      'status': status,
      'source': source,
      'manual_entry_type': manualEntryType,
      'notes': notes,
      'assigned_to_sales_manager': assignedToSalesManager,
      'assigned_to_sales_agent': assignedToSalesAgent,
      'referred_by_agent_code': referredByAgentCode,
      'created_by': createdBy,
      'sold_package': soldPackage,
      'package_price': packagePrice,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

