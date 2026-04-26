import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/job_post.dart';
import '../utils/helpers.dart';

class JobPostService {
  String _extractErrorMessage(http.Response res, String defaultMsg) {
    try {
      final body = jsonDecode(res.body);
      final detail = body['detail'];
      if (detail == null) return defaultMsg;
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first.containsKey('msg')) {
          return first['msg'].toString();
        }
        return detail.toString();
      }
      return defaultMsg;
    } catch (_) {
      return defaultMsg;
    }
  }

  Future<JobPost> createPost(String token, Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.jobPosts}/'),
      headers: Helpers.getAuthHeaders(token),
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 201) return JobPost.fromJson(jsonDecode(res.body));
    throw Exception(_extractErrorMessage(res, 'Failed to create post'));
  }

  Future<List<JobPost>> getMyPosts(String token) async {
    final res = await http.get(
      Uri.parse('${ApiConfig.jobPosts}/my'),
      headers: Helpers.getAuthHeaders(token),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).map((j) => JobPost.fromJson(j)).toList();
    }
    throw Exception(_extractErrorMessage(res, 'Failed to fetch your posts'));
  }

  Future<List<JobPost>> getOpenPosts(String token) async {
    final res = await http.get(
      Uri.parse('${ApiConfig.jobPosts}/'),
      headers: Helpers.getAuthHeaders(token),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).map((j) => JobPost.fromJson(j)).toList();
    }
    throw Exception(_extractErrorMessage(res, 'Failed to fetch posts'));
  }

  Future<JobPost> updatePost(String token, int postId, Map<String, dynamic> data) async {
    final res = await http.patch(
      Uri.parse('${ApiConfig.jobPosts}/$postId'),
      headers: Helpers.getAuthHeaders(token),
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) return JobPost.fromJson(jsonDecode(res.body));
    throw Exception(_extractErrorMessage(res, 'Failed to update post'));
  }

  Future<void> deletePost(String token, int postId) async {
    final res = await http.delete(
      Uri.parse('${ApiConfig.jobPosts}/$postId'),
      headers: Helpers.getAuthHeaders(token),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode != 204) {
      throw Exception(_extractErrorMessage(res, 'Failed to delete post'));
    }
  }

  Future<JobApplication> applyToJob(String token, int postId, Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.jobPosts}/$postId/apply'),
      headers: Helpers.getAuthHeaders(token),
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 201) return JobApplication.fromJson(jsonDecode(res.body));
    throw Exception(_extractErrorMessage(res, 'Failed to apply'));
  }

  Future<JobApplication> updateApplicationStatus(
      String token, int postId, int appId, String status) async {
    final res = await http.patch(
      Uri.parse('${ApiConfig.jobPosts}/$postId/applications/$appId'),
      headers: Helpers.getAuthHeaders(token),
      body: jsonEncode({'status': status}),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) return JobApplication.fromJson(jsonDecode(res.body));
    throw Exception(_extractErrorMessage(res, 'Failed to update application'));
  }

  Future<void> completeTask(String token, int postId, int appId, String code) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.jobPosts}/$postId/applications/$appId/complete'),
      headers: Helpers.getAuthHeaders(token),
      body: jsonEncode({'code': code}),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(_extractErrorMessage(response, 'Failed to complete task'));
    }
  }

  Future<List<JobApplication>> getMyApplications(String token) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.jobPosts}/worker/my-applications'),
      headers: Helpers.getAuthHeaders(token),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => JobApplication.fromJson(e)).toList();
    }
    throw Exception(_extractErrorMessage(response, 'Failed to fetch my applications'));
  }
}