import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../utils/helpers.dart';

class UserService {
  Future<Map<String, dynamic>> updateProfile(
      String token, Map<String, dynamic> data) async {
    final res = await http.patch(
      Uri.parse(ApiConfig.profile),
      headers: Helpers.getAuthHeaders(token),
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception(jsonDecode(res.body)['detail'] ?? 'Failed to update profile');
  }

  Future<Map<String, dynamic>> search(String query) async {
    final uri = Uri.parse(ApiConfig.search).replace(queryParameters: {'q': query});
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Search failed');
  }

  Future<Map<String, dynamic>> uploadProfileImage(
      String token, String imagePath) async {
    final uri = Uri.parse('${ApiConfig.profile}/image');
    final request = http.MultipartRequest('POST', uri);
    
    // getAuthHeaders includes 'Content-Type': 'application/json'
    // MultipartRequest sets its own Content-Type for boundary mapping
    final headers = Helpers.getAuthHeaders(token);
    headers.remove('Content-Type');
    request.headers.addAll(headers);

    final file = await http.MultipartFile.fromPath('file', imagePath);
    request.files.add(file);

    final response = await request.send().timeout(const Duration(seconds: 30));
    final responseData = await response.stream.bytesToString();

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(responseData);
    }
    
    // Attempt parsing json error
    try {
      throw Exception(jsonDecode(responseData)['detail']);
    } catch (_) {
      throw Exception('Failed to upload image');
    }
  }
}