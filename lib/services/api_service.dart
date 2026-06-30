import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  // Base URLs
  static const String baseUrlEmulator = 'http://10.0.2.2:8000/api/v1'; // For Android emulator
  static const String baseUrlPhysical = 'http://192.168.153.32:8000/api/v1'; // Your PC's IP on hotspot
  
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  // Use this for physical device - CHANGE THIS TO YOUR PC's IP ADDRESS
  static String get activeUrl => baseUrlPhysical;
  
  // Save token
  static Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }
  
  // Get token
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }
  
  // Clear tokens (logout)
  static Future<void> clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }
  
  // Login
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$activeUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );
      
      final data = json.decode(response.body);
      
      if (response.statusCode == 200 && data['access_token'] != null) {
        await saveTokens(data['access_token'], data['refresh_token']);
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'error': data['detail'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }
  
  // Register
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String phone,
    required String location,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$activeUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'location': location,
          'password': password,
        }),
      );
      
      final data = json.decode(response.body);
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        if (data['access_token'] != null) {
          await saveTokens(data['access_token'], data['refresh_token']);
        }
        return {'success': true, 'data': data};
      } else {
        String error = data['detail'] ?? 'Registration failed';
        if (data['errors'] != null) {
          error = data['errors'].map((e) => e['msg']).join(', ');
        }
        return {'success': false, 'error': error};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }
  
  // Get user profile
  static Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final token = await getAccessToken();
      if (token == null) return null;
      
      final response = await http.get(
        Uri.parse('$activeUrl/auth/me'),
        headers: {'Authorization': 'Bearer $token'},
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  // Detect food from image
  static Future<Map<String, dynamic>> detectFood(File imageFile) async {
    try {
      final token = await getAccessToken();
      if (token == null) {
        return {'success': false, 'error': 'Not authenticated'};
      }
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$activeUrl/food/detect-food'),
      );
      
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
      
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final data = json.decode(responseData);
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'error': data['detail'] ?? 'Detection failed'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }
}