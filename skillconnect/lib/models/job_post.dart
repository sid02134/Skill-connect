import 'package:flutter/foundation.dart';

// SkillConnect — Job Post & Application Models

enum JobPostStatus { open, closed }
enum ApplicationStatus { pending, accepted, rejected, completed }

class JobApplication {
  final int id;
  final int jobPostId;
  final int workerId;
  final String? coverLetter;
  final int? proposedRate;
  final ApplicationStatus status;
  final String? completionCode;
  final String createdAt;
  final String? workerName;
  final double? workerRating;
  final String? workerImage;

  JobApplication({
    required this.id,
    required this.jobPostId,
    required this.workerId,
    this.coverLetter,
    this.proposedRate,
    required this.status,
    this.completionCode,
    required this.createdAt,
    this.workerName,
    this.workerRating,
    this.workerImage,
  });

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    ApplicationStatus parseStatus(String s) {
      switch (s) {
        case 'accepted': return ApplicationStatus.accepted;
        case 'rejected': return ApplicationStatus.rejected;
        case 'completed': return ApplicationStatus.completed;
        default:         return ApplicationStatus.pending;
      }
    }
    return JobApplication(
      id: json['id'],
      jobPostId: json['job_post_id'],
      workerId: json['worker_id'],
      coverLetter: json['cover_letter'],
      proposedRate: json['proposed_rate'],
      status: parseStatus(json['status'] ?? 'pending'),
      completionCode: json['completion_code'],
      createdAt: json['created_at'],
      workerName: json['worker_name'],
      workerRating: (json['worker_rating'] as num?)?.toDouble(),
      workerImage: json['worker_image'],
    );
  }
}

class JobPost {
  final int id;
  final int customerId;
  final int? serviceId;
  final String title;
  final String description;
  final int? budget;
  final String location;
  final JobPostStatus status;
  final String createdAt;
  final String updatedAt;
  final String? customerName;
  final String? customerImage;
  final String? serviceName;
  final int applicationCount;
  final List<JobApplication> applications;

  JobPost({
    required this.id,
    required this.customerId,
    this.serviceId,
    required this.title,
    required this.description,
    this.budget,
    required this.location,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.customerName,
    this.customerImage,
    this.serviceName,
    this.applicationCount = 0,
    this.applications = const [],
  });

  factory JobPost.fromJson(Map<String, dynamic> json) {
    final cust = json['customer'] as Map<String, dynamic>?;
    List<JobApplication> apps = [];
    try {
      if (json['applications'] != null) {
        for (var a in (json['applications'] as List)) {
          try {
            apps.add(JobApplication.fromJson(a as Map<String, dynamic>));
          } catch (e) {
            debugPrint('Error parsing job application: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('Error parsing applications list: $e');
    }
    return JobPost(
      id: json['id'],
      customerId: json['customer_id'],
      serviceId: json['service_id'],
      title: json['title'],
      description: json['description'],
      budget: json['budget'],
      location: json['location'],
      status: json['status'] == 'closed' ? JobPostStatus.closed : JobPostStatus.open,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      customerName: cust?['full_name'],
      customerImage: cust?['profile_image_url'],
      serviceName: json['service_name'],
      applicationCount: json['application_count'] ?? 0,
      applications: apps,
    );
  }
}