import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String baseUrl = 'https://brightleads-app.onrender.com';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Get authentication headers with JWT Bearer token
  Future<Map<String, String>> _getHeaders({bool requiresAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    
    if (requiresAuth) {
      final accessToken = await _storage.read(key: 'access_token');
      if (accessToken != null) {
        headers['Authorization'] = 'Bearer $accessToken';
      }
    }
    
    return headers;
  }

  // Refresh access token using refresh token
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null) {
        print('⚠️ No refresh token available');
        return false;
      }

      print('🔄 Refreshing access token...');
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/refresh/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refresh': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final newAccessToken = data['access'];
        if (newAccessToken != null) {
          await _storage.write(key: 'access_token', value: newAccessToken);
          print('✅ Token refreshed successfully');
          return true;
        }
      } else {
        print('❌ Token refresh failed. Status: ${response.statusCode}');
        // Refresh token expired, clear all tokens
        await logout();
      }
      return false;
    } catch (e) {
      print('💥 Error refreshing token: $e');
      return false;
    }
  }

  // Make authenticated request with automatic token refresh and permission error handling
  Future<http.Response> _makeRequest(
    Future<http.Response> Function() request, {
    bool requiresAuth = true,
  }) async {
    var response = await request();

    // If 401 and requires auth, try to refresh token and retry
    if (response.statusCode == 401 && requiresAuth) {
      print('⚠️ Got 401, attempting token refresh...');
      final refreshed = await _refreshToken();
      if (refreshed) {
        // Retry the request with new token
        response = await request();
      }
    }

    // Log permission errors (403)
    if (response.statusCode == 403) {
      print('🚫 Permission denied (403)');
      try {
        final errorData = json.decode(response.body);
        print('📥 Permission error: ${errorData['error'] ?? errorData['message'] ?? 'Access denied'}');
      } catch (e) {
        print('📥 Permission error (non-JSON): ${response.body.substring(0, 200)}');
      }
    }

    return response;
  }

  // Login using JWT authentication
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      print('🔐 Attempting JWT login for: $username');
      print('🌐 Base URL: $baseUrl');

      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      print('📥 Login response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final accessToken = data['access'];
        final refreshToken = data['refresh'];
        final user = data['user'];

        if (accessToken != null && refreshToken != null && user != null) {
          // Store tokens
          await _storage.write(key: 'access_token', value: accessToken);
          await _storage.write(key: 'refresh_token', value: refreshToken);
          
          // Store user data
          await _storage.write(key: 'user_data', value: json.encode(user));
          await _storage.write(key: 'user_id', value: user['id'].toString());
          await _storage.write(key: 'user_role', value: user['role'] ?? 'Sales Agent');

          print('✅ Login successful');
          return {'success': true, 'user': user};
        } else {
          return {'success': false, 'error': 'Invalid response from server'};
        }
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['error'] ?? 
                            errorData['detail'] ?? 
                            'Login failed. Please check your credentials.';
        print('❌ Login failed: $errorMessage');
        return {'success': false, 'error': errorMessage};
      }
    } catch (e, stackTrace) {
      print('💥 Exception during login: $e');
      print('📚 Stack trace: $stackTrace');
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  // Get current user
  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final headers = await _getHeaders(requiresAuth: true);
      final response = await _makeRequest(
        () => http.get(
          Uri.parse('$baseUrl/api/auth/user/'),
          headers: headers,
        ),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'user': json.decode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch user'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Get all leads
  Future<Map<String, dynamic>> getLeads({
    Map<String, String>? filters,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final headers = await _getHeaders(requiresAuth: false); // Public endpoint
      
      final queryParams = <String, String>{
        'page': page.toString(),
        'page_size': pageSize.toString(),
      };
      
      if (filters != null && filters.isNotEmpty) {
        queryParams.addAll(filters);
      }
      
      final uri = Uri.parse('$baseUrl/api/leads/all-leads/').replace(
        queryParameters: queryParams,
      );
      
      print('📡 Fetching leads from: $uri');
      final response = await http.get(uri, headers: headers);

      print('📥 Response status: ${response.statusCode}');
      print('📥 Content-Type: ${response.headers['content-type']}');

      if (response.statusCode == 200) {
        try {
          final responseData = json.decode(response.body);
          print('📥 Leads response type: ${responseData.runtimeType}');
          
          // Handle the new API response structure
          if (responseData['success'] == true && responseData['data'] != null) {
            final data = responseData['data'];
            return {
              'success': true,
              'data': {
                'leads': data['leads'] ?? [],
                'pagination': data['pagination'] ?? {},
              }
            };
          } else {
            return {'success': true, 'data': responseData};
          }
        } catch (e) {
          print('💥 Error parsing JSON: $e');
          print('📥 Response body: ${response.body.substring(0, 500)}');
          return {'success': false, 'error': 'Failed to parse response: $e'};
        }
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['error'] ?? 
                            errorData['message'] ?? 
                            'Failed to fetch leads';
        print('❌ Failed to fetch leads. Status: ${response.statusCode}');
        return {'success': false, 'error': errorMessage};
      }
    } catch (e, stackTrace) {
      print('💥 Exception in getLeads: $e');
      print('📚 Stack trace: $stackTrace');
      return {'success': false, 'error': e.toString()};
    }
  }

  // Get closed customers
  Future<Map<String, dynamic>> getClosedCustomers({
    Map<String, String>? filters,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final headers = await _getHeaders(requiresAuth: false); // Public endpoint
      
      final queryParams = <String, String>{
        'page': page.toString(),
        'page_size': pageSize.toString(),
      };
      
      if (filters != null && filters.isNotEmpty) {
        queryParams.addAll(filters);
      }
      
      final uri = Uri.parse('$baseUrl/api/leads/closed-customers/').replace(
        queryParameters: queryParams,
      );
      
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true && responseData['data'] != null) {
          final data = responseData['data'];
          return {
            'success': true,
            'data': {
              'customers': data['customers'] ?? [],
              'pagination': data['pagination'] ?? {},
            }
          };
        }
        return {'success': true, 'data': responseData};
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'error': errorData['error'] ?? 'Failed to fetch closed customers'
        };
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Create lead - Uses API endpoint with JWT authentication
  // Backend automatically handles role-based assignment based on authenticated user
  Future<Map<String, dynamic>> createLead(Map<String, dynamic> leadData) async {
    try {
      print('📝 Creating lead with data: $leadData');
      
      final headers = await _getHeaders(requiresAuth: true);
      
      // Use API endpoint with JWT authentication
      // Backend will automatically assign lead based on user's role:
      // - Sales Manager/Management: assigned to them
      // - Sales Agent: assigned to them (and their Sales Manager)
      // - Staff: unassigned (managed by staff)
      // - Manager: randomly assigned to a Sales Manager
      final apiUrl = '$baseUrl/api/leads/create/';
      print('📡 POST to API endpoint: $apiUrl');
      print('📤 API data: ${json.encode(leadData)}');
      
      final response = await _makeRequest(
        () => http.post(
          Uri.parse(apiUrl),
          headers: headers,
          body: json.encode(leadData),
        ),
      );
      
      print('📥 API response status: ${response.statusCode}');
      print('📥 API response body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final responseData = json.decode(response.body);
          print('✅ Lead created successfully via API endpoint');
          return {'success': true, 'data': responseData};
        } catch (e) {
          print('✅ Lead created successfully via API endpoint (non-JSON response)');
          return {'success': true, 'message': 'Lead created successfully'};
        }
      } else if (response.statusCode == 403) {
        // Permission denied - user doesn't have permission to create leads
        try {
          final errorData = json.decode(response.body);
          return {
            'success': false,
            'error': errorData['error'] ?? errorData['detail'] ?? 'You do not have permission to create leads',
            'code': 'PERMISSION_DENIED'
          };
        } catch (e) {
          return {
            'success': false,
            'error': 'You do not have permission to create leads',
            'code': 'PERMISSION_DENIED'
          };
        }
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'error': 'Create lead endpoint not found (404). The endpoint /api/leads/ does not exist. Please check with your backend team for the correct API endpoint to create leads. Possible endpoints: /api/leads/, /api/leads/create/, or /api/forms/submit/'
        };
      } else {
        // Handle validation errors and other errors
        try {
          final errorData = json.decode(response.body);
          print('❌ Error response: $errorData');
          
          // Handle validation errors
          if (errorData is Map) {
            if (errorData.containsKey('error')) {
              return {
                'success': false,
                'error': errorData['error'] is String 
                    ? errorData['error']
                    : errorData['error'].toString()
              };
            } else if (errorData.containsKey('message')) {
              return {
                'success': false,
                'error': errorData['message'] is String
                    ? errorData['message']
                    : errorData['message'].toString()
              };
            } else if (errorData.containsKey('detail')) {
              return {
                'success': false,
                'error': errorData['detail'] is String
                    ? errorData['detail']
                    : errorData['detail'].toString()
              };
            } else {
              // Handle field validation errors
              final errors = <String>[];
              errorData.forEach((key, value) {
                if (value is List) {
                  errors.add('$key: ${value.join(", ")}');
                } else if (value is String) {
                  errors.add('$key: $value');
                } else {
                  errors.add('$key: ${value.toString()}');
                }
              });
              return {
                'success': false,
                'error': errors.isEmpty 
                    ? 'Failed to create lead'
                    : errors.join('\n')
              };
            }
          }
        } catch (parseError) {
          print('💥 Error parsing error response: $parseError');
          return {
            'success': false,
            'error': 'Failed to create lead. Status: ${response.statusCode}\nResponse: ${response.body.substring(0, 200)}'
          };
        }
        
        return {
          'success': false,
          'error': 'Failed to create lead. Status: ${response.statusCode}'
        };
      }
    } catch (e, stackTrace) {
      print('💥 Exception in createLead: $e');
      print('📚 Stack trace: $stackTrace');
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  // Update lead with permission error handling
  Future<Map<String, dynamic>> updateLead(int leadId, Map<String, dynamic> leadData) async {
    try {
      final headers = await _getHeaders(requiresAuth: true);
      final response = await _makeRequest(
        () => http.put(
          Uri.parse('$baseUrl/leads/$leadId/edit/'),
          headers: headers,
          body: json.encode(leadData),
        ),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else if (response.statusCode == 403) {
        // Permission denied
        try {
          final errorData = json.decode(response.body);
          return {
            'success': false,
            'error': errorData['error'] ?? 'You do not have permission to edit this lead',
            'code': 'PERMISSION_DENIED'
          };
        } catch (e) {
          return {
            'success': false,
            'error': 'You do not have permission to edit this lead',
            'code': 'PERMISSION_DENIED'
          };
        }
      } else {
        try {
          final errorData = json.decode(response.body);
          return {
            'success': false,
            'error': errorData['error'] ?? errorData['message'] ?? 'Failed to update lead'
          };
        } catch (e) {
          return {
            'success': false,
            'error': 'Failed to update lead. Status: ${response.statusCode}'
          };
        }
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  // Get lead details - Since there's no single lead endpoint, we fetch from all-leads
  // and filter by ID, or use the lead from the list if available
  Future<Map<String, dynamic>> getLeadDetails(int leadId) async {
    try {
      print('📡 Fetching lead details for ID: $leadId');
      
      // Try to get from all-leads endpoint with search (API doesn't have single lead endpoint)
      // We'll search for the lead by fetching a page and finding it, or use a workaround
      final headers = await _getHeaders(requiresAuth: false); // Public endpoint
      
      // Since there's no direct endpoint, we'll fetch from all-leads and search
      // The API might support searching by ID, but if not, we'll fetch and filter
      final uri = Uri.parse('$baseUrl/api/leads/all-leads/').replace(
        queryParameters: {
          'page': '1',
          'page_size': '100', // Fetch more to increase chance of finding it
        },
      );
      
      print('📡 Fetching from all-leads to find lead $leadId');
      final response = await http.get(uri, headers: headers);

      print('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        try {
          final responseData = json.decode(response.body);
          
          // Handle the API response structure
          List<dynamic> leads = [];
          if (responseData['success'] == true && responseData['data'] != null) {
            leads = responseData['data']['leads'] ?? [];
          } else if (responseData['data'] != null && responseData['data']['leads'] != null) {
            leads = responseData['data']['leads'];
          }
          
          // Find the lead with matching ID
          dynamic leadData;
          try {
            leadData = leads.firstWhere(
              (lead) => lead['id'] == leadId,
            );
          } catch (e) {
            leadData = null;
          }
          
          if (leadData != null) {
            print('✅ Found lead $leadId');
            return {'success': true, 'data': leadData};
          } else {
            // If not found in first page, try searching through more pages
            print('⚠️ Lead $leadId not found in first page, trying to search...');
            
            // Try with a larger page size or multiple pages
            for (int page = 1; page <= 5; page++) {
              final pageUri = Uri.parse('$baseUrl/api/leads/all-leads/').replace(
                queryParameters: {
                  'page': page.toString(),
                  'page_size': '100',
                },
              );
              
              final pageResponse = await http.get(pageUri, headers: headers);
              if (pageResponse.statusCode == 200) {
                final pageData = json.decode(pageResponse.body);
                List<dynamic> pageLeads = [];
                if (pageData['success'] == true && pageData['data'] != null) {
                  pageLeads = pageData['data']['leads'] ?? [];
                }
                
                dynamic foundLead;
                try {
                  foundLead = pageLeads.firstWhere(
                    (lead) => lead['id'] == leadId,
                  );
                } catch (e) {
                  foundLead = null;
                }
                
                if (foundLead != null) {
                  print('✅ Found lead $leadId on page $page');
                  return {'success': true, 'data': foundLead};
                }
              }
            }
            
            return {
              'success': false,
              'error': 'Lead with ID $leadId not found'
            };
          }
        } catch (e) {
          print('💥 Error parsing response: $e');
          return {'success': false, 'error': 'Failed to parse lead details: $e'};
        }
      } else {
        final errorMessage = response.body;
        print('❌ Failed to fetch lead details. Status: ${response.statusCode}');
        return {
          'success': false,
          'error': 'Failed to fetch lead details. Status: ${response.statusCode}'
        };
      }
    } catch (e, stackTrace) {
      print('💥 Exception in getLeadDetails: $e');
      print('📚 Stack trace: $stackTrace');
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  // Transfer lead with proper permission error handling
  Future<Map<String, dynamic>> transferLead(int leadId, int salesManagerId) async {
    try {
      final headers = await _getHeaders(requiresAuth: true);
      final response = await _makeRequest(
        () => http.post(
          Uri.parse('$baseUrl/api/leads/$leadId/transfer/'),
          headers: headers,
          body: json.encode({
            'assigned_to_sales_manager_id': salesManagerId,
          }),
        ),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return {'success': true, 'data': responseData};
      } else if (response.statusCode == 403) {
        // Permission denied
        try {
          final errorData = json.decode(response.body);
          return {
            'success': false,
            'error': errorData['error'] ?? 'You do not have permission to transfer this lead',
            'code': 'PERMISSION_DENIED'
          };
        } catch (e) {
          return {
            'success': false,
            'error': 'You do not have permission to transfer this lead',
            'code': 'PERMISSION_DENIED'
          };
        }
      } else if (response.statusCode == 400) {
        // Bad request (e.g., invalid target user)
        try {
          final errorData = json.decode(response.body);
          return {
            'success': false,
            'error': errorData['error'] ?? 'Invalid transfer request',
            'code': 'BAD_REQUEST'
          };
        } catch (e) {
          return {
            'success': false,
            'error': 'Invalid transfer request',
            'code': 'BAD_REQUEST'
          };
        }
      } else {
        try {
          final errorData = json.decode(response.body);
          return {
            'success': false,
            'error': errorData['error'] ?? errorData['message'] ?? 'Failed to transfer lead'
          };
        } catch (e) {
          return {
            'success': false,
            'error': 'Failed to transfer lead. Status: ${response.statusCode}'
          };
        }
      }
    } catch (e) {
      return {'success': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  // Get transfer options
  Future<Map<String, dynamic>> getTransferOptions(int leadId) async {
    try {
      final headers = await _getHeaders(requiresAuth: true);
      final response = await _makeRequest(
        () => http.get(
          Uri.parse('$baseUrl/api/leads/$leadId/transfer/options/'),
          headers: headers,
        ),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to get transfer options'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Get all users (Manager only)
  Future<Map<String, dynamic>> getUsers() async {
    try {
      final headers = await _getHeaders(requiresAuth: true);
      final response = await _makeRequest(
        () => http.get(
          Uri.parse('$baseUrl/users/'),
          headers: headers,
        ),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch users'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Get user details
  Future<Map<String, dynamic>> getUserDetails(int userId) async {
    try {
      final headers = await _getHeaders(requiresAuth: true);
      final response = await _makeRequest(
        () => http.get(
          Uri.parse('$baseUrl/users/$userId/'),
          headers: headers,
        ),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch user details'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Get all sales agents
  Future<Map<String, dynamic>> getSalesAgents({String? search}) async {
    try {
      final headers = await _getHeaders(requiresAuth: true);
      String url = '$baseUrl/api/users/agents/';
      if (search != null && search.isNotEmpty) {
        url += '?search=$search';
      }
      
      final response = await _makeRequest(
        () => http.get(Uri.parse(url), headers: headers),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch agents'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Get user statistics
  Future<Map<String, dynamic>> getUserStatistics(int userId) async {
    try {
      final headers = await _getHeaders(requiresAuth: true);
      final response = await _makeRequest(
        () => http.get(
          Uri.parse('$baseUrl/api/users/$userId/statistics/'),
          headers: headers,
        ),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'error': 'Failed to fetch statistics'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken != null) {
        try {
          await http.post(
            Uri.parse('$baseUrl/api/auth/logout/'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'refresh': refreshToken}),
          );
        } catch (e) {
          print('⚠️ Logout API call failed: $e');
        }
      }
    } finally {
      // Clear all stored data
      await _storage.deleteAll();
    }
  }

  // Get stored user data
  Future<Map<String, dynamic>?> getStoredUser() async {
    try {
      final userData = await _storage.read(key: 'user_data');
      if (userData != null) {
        return json.decode(userData);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final accessToken = await _storage.read(key: 'access_token');
    return accessToken != null;
  }
}
