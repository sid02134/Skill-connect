import 'package:flutter/material.dart';
import '../models/job_post.dart';
import '../services/job_post_service.dart';

class JobPostProvider extends ChangeNotifier {
  final JobPostService _svc = JobPostService();

  List<JobPost> _myPosts = [];
  List<JobPost> _openPosts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<JobPost> get myPosts => _myPosts;
  List<JobPost> get openPosts => _openPosts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> createPost(String token, Map<String, dynamic> data) async {
    _isLoading = true; _errorMessage = null; notifyListeners();
    try {
      final post = await _svc.createPost(token, data);
      _myPosts.insert(0, post);
      _isLoading = false; notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false; notifyListeners();
      return false;
    }
  }

  Future<void> fetchMyPosts(String token) async {
    _isLoading = true; _errorMessage = null; notifyListeners();
    try {
      _myPosts = await _svc.getMyPosts(token);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false; notifyListeners();
    }
  }

  Future<void> fetchOpenPosts(String token) async {
    _isLoading = true; _errorMessage = null; notifyListeners();
    try {
      _openPosts = await _svc.getOpenPosts(token);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false; notifyListeners();
    }
  }

  Future<bool> updatePost(String token, int postId, Map<String, dynamic> data) async {
    try {
      final updated = await _svc.updatePost(token, postId, data);
      final idx = _myPosts.indexWhere((p) => p.id == postId);
      if (idx != -1) _myPosts[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePost(String token, int postId) async {
    try {
      await _svc.deletePost(token, postId);
      _myPosts.removeWhere((p) => p.id == postId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> applyToJob(String token, int postId, Map<String, dynamic> data) async {
    try {
      await _svc.applyToJob(token, postId, data);
      await fetchMyApplications(token);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateApplicationStatus(
    String token,
    int postId,
    int appId,
    String status,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _svc.updateApplicationStatus(token, postId, appId, status);
      _myPosts = await _svc.getMyPosts(token);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<bool> completeTask(String token, int postId, int appId, String code) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _svc.completeTask(token, postId, appId, code);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  List<JobApplication> _myApplications = [];
  List<JobApplication> get myApplications => _myApplications;

  Future<void> fetchMyApplications(String token) async {
    _isLoading = true; _errorMessage = null; notifyListeners();
    try {
      _myApplications = await _svc.getMyApplications(token);
    } catch(e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false; notifyListeners();
    }
  }

  void clearError() { _errorMessage = null; notifyListeners(); }

  void reset() {
    _myPosts = [];
    _openPosts = [];
    _myApplications = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  int get totalPendingApplications {
    int count = 0;
    for (var post in _myPosts) {
      count += post.applications.where((a) => a.status == ApplicationStatus.pending).length;
    }
    return count;
  }
}
