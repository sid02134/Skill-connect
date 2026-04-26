import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/worker.dart';
import '../models/service.dart';

/// SkillConnect — Worker Service
///
/// HTTP calls for worker search, detail, and service categories.

class WorkerService {
  /// GET /workers/?service_id=X&area=Y → returns filtered list
  Future<List<Worker>> listWorkers(
    String token, {
    int? serviceId,
    String? area,
    double? minRating,
  }) async {
    try {
      final queryParameters = <String, String>{};
      if (serviceId != null) queryParameters['service_id'] = serviceId.toString();
      if (area != null && area.isNotEmpty) queryParameters['area'] = area;
      if (minRating != null) queryParameters['min_rating'] = minRating.toString();
      final url = Uri.parse('${ApiConfig.workers}/').replace(
        queryParameters: queryParameters.isEmpty ? null : queryParameters,
      );

      final response = await http
          .get(url)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((w) => Worker.fromJson(w)).toList();
      } else {
        throw Exception('Failed to fetch workers');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }

  /// GET /workers/{id} → returns full worker detail
  Future<WorkerDetail> getWorkerDetail(int workerId) async {
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.workers}/$workerId'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return WorkerDetail.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Worker not found');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }

  /// GET /services/ → returns all service categories
  Future<List<ServiceCategory>> listServices() async {
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.services}/'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((s) => ServiceCategory.fromJson(s)).toList();
      } else {
        throw Exception('Failed to fetch services');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Connection failed');
    }
  }
}
