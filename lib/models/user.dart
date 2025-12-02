class User {
  final int id;
  final String username;
  final String email;
  final String? firstName;
  final String? lastName;
  final String role;
  final String? agentCode;
  final String? phoneNumber;
  final bool isActive;
  final DateTime? dateJoined;
  final DateTime? lastLogin;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.firstName,
    this.lastName,
    required this.role,
    this.agentCode,
    this.phoneNumber,
    required this.isActive,
    this.dateJoined,
    this.lastLogin,
  });

  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    } else if (firstName != null) {
      return firstName!;
    } else if (lastName != null) {
      return lastName!;
    }
    return username;
  }

  factory User.fromJson(Map<String, dynamic> json) {
    // Handle full_name field from new API
    String? firstName = json['first_name'] as String?;
    String? lastName = json['last_name'] as String?;
    
    // If full_name is provided but first_name/last_name are not, parse it
    if ((firstName == null || lastName == null) && json['full_name'] != null) {
      final fullName = json['full_name'] as String;
      final nameParts = fullName.split(' ');
      if (nameParts.length >= 2) {
        firstName = nameParts.first;
        lastName = nameParts.sublist(1).join(' ');
      } else if (nameParts.length == 1) {
        firstName = nameParts.first;
      }
    }
    
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      firstName: firstName,
      lastName: lastName,
      role: json['role'] as String,
      agentCode: json['agent_code'] as String?,
      phoneNumber: json['phone_number'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      dateJoined: json['date_joined'] != null
          ? DateTime.parse(json['date_joined'] as String)
          : null,
      lastLogin: json['last_login'] != null
          ? DateTime.parse(json['last_login'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'role': role,
      'agent_code': agentCode,
      'phone_number': phoneNumber,
      'is_active': isActive,
      'date_joined': dateJoined?.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
    };
  }
}

