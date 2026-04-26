import 'package:flutter/material.dart';
import '../models/worker.dart';
import '../models/service.dart';
import '../services/worker_service.dart';

/// SkillConnect — Worker Provider
///
/// Manages worker list, detail, and service categories state.

class WorkerProvider extends ChangeNotifier {
  final WorkerService _workerService = WorkerService();

  List<Worker> _workers = [];
  WorkerDetail? _selectedWorker;
  List<ServiceCategory> _services = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Worker> get workers => _workers;
  WorkerDetail? get selectedWorker => _selectedWorker;
  List<ServiceCategory> get services => _services;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Fetch workers with optional filters.
  Future<void> fetchWorkers(
    String token, {
    int? serviceId,
    String? area,
    double? minRating,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _workers = await _workerService.listWorkers(
        token,
        serviceId: serviceId,
        area: area,
        minRating: minRating,
      );
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch full worker detail by ID.
  Future<void> fetchWorkerDetail(int workerId) async {
    _isLoading = true;
    _errorMessage = null;
    _selectedWorker = null;
    notifyListeners();

    try {
      _selectedWorker = await _workerService.getWorkerDetail(workerId);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch all service categories.
  Future<void> fetchServices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _services = await _workerService.listServices();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
