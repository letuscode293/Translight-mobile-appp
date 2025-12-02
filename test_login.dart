import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  const baseUrl = 'https://brightleads.onrender.com';
  const username = 'mjmarfo@translightsolar.com';
  const password = 'Dev@trans';
  
  print('🔐 Testing login for: $username');
  print('🌐 Base URL: $baseUrl\n');
  
  final credentials = base64Encode(utf8.encode('$username:$password'));
  final authHeaders = {
    'Content-Type': 'application/json',
    'Authorization': 'Basic $credentials',
  };
  
  // Test 1: Try /api/users/agents/
  print('📡 Test 1: GET /api/users/agents/');
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/api/users/agents/'),
      headers: authHeaders,
    );
    print('   Status: ${response.statusCode}');
    print('   Headers: ${response.headers}');
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('   ✅ Success! Found ${data['agents']?.length ?? 0} agents');
      final agents = data['agents'] as List?;
      if (agents != null) {
        final user = agents.firstWhere(
          (u) => (u['email'] as String?)?.toLowerCase() == username.toLowerCase(),
          orElse: () => null,
        );
        if (user != null) {
          print('   ✅ User found: ${user['username']} (${user['email']})');
        } else {
          print('   ⚠️ User not in agents list');
        }
      }
    } else {
      print('   ❌ Failed: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');
    }
  } catch (e) {
    print('   💥 Exception: $e');
  }
  
  print('\n');
  
  // Test 2: Try /api/users/
  print('📡 Test 2: GET /api/users/');
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/api/users/'),
      headers: authHeaders,
    );
    print('   Status: ${response.statusCode}');
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('   ✅ Success! Found ${data['users']?.length ?? 0} users');
      final users = data['users'] as List?;
      if (users != null) {
        final user = users.firstWhere(
          (u) => (u['email'] as String?)?.toLowerCase() == username.toLowerCase(),
          orElse: () => null,
        );
        if (user != null) {
          print('   ✅ User found: ${user['username']} (${user['email']})');
        } else {
          print('   ⚠️ User not in users list');
        }
      }
    } else {
      print('   ❌ Failed: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');
    }
  } catch (e) {
    print('   💥 Exception: $e');
  }
  
  print('\n');
  
  // Test 3: Try /accounts/login/
  print('📡 Test 3: POST /accounts/login/');
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/accounts/login/'),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'username': username,
        'password': password,
      },
    );
    print('   Status: ${response.statusCode}');
    print('   Headers: ${response.headers}');
    if (response.statusCode == 200 || response.statusCode == 302) {
      print('   ✅ Login endpoint exists and responded');
    } else {
      print('   Response: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');
    }
  } catch (e) {
    print('   💥 Exception: $e');
  }
}



