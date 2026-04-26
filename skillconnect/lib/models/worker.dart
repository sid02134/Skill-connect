// SkillConnect — Worker Models

class Worker {
  final int id;
  final int userId;
  final String? fullName;
  final String? profileImageUrl;
  final String? bio;
  final int experienceYears;
  final double ratingAvg;
  final int totalReviews;
  final String? serviceArea;
  final bool isAvailable;
  final String? createdAt;

  Worker({
    required this.id,
    required this.userId,
    this.fullName,
    this.profileImageUrl,
    this.bio,
    required this.experienceYears,
    required this.ratingAvg,
    required this.totalReviews,
    this.serviceArea,
    required this.isAvailable,
    this.createdAt,
  });

  factory Worker.fromJson(Map<String, dynamic> json) {
    return Worker(
      id: json['id'],
      userId: json['user_id'],
      fullName: json['full_name'],
      profileImageUrl: json['profile_image_url'],
      bio: json['bio'],
      experienceYears: json['experience_years'] ?? 0,
      ratingAvg: double.tryParse(json['rating_avg'].toString()) ?? 0.0,
      totalReviews: json['total_reviews'] ?? 0,
      serviceArea: json['service_area'],
      isAvailable: json['is_available'] ?? true,
      createdAt: json['created_at']?.toString(),
    );
  }
}

/// Rich worker detail with user info and services
class WorkerDetail {
  final int id;
  final int userId;
  final String fullName;
  final String? email;
  final String? phone;
  final String? profileImageUrl;
  final String? bio;
  final int experienceYears;
  final double ratingAvg;
  final int totalReviews;
  final String? serviceArea;
  final bool isAvailable;
  final List<WorkerServiceItem> services;
  final String? createdAt;

  WorkerDetail({
    required this.id,
    required this.userId,
    required this.fullName,
    this.email,
    this.phone,
    this.profileImageUrl,
    this.bio,
    required this.experienceYears,
    required this.ratingAvg,
    required this.totalReviews,
    this.serviceArea,
    required this.isAvailable,
    required this.services,
    this.createdAt,
  });

  factory WorkerDetail.fromJson(Map<String, dynamic> json) {
    return WorkerDetail(
      id: json['id'],
      userId: json['user_id'],
      fullName: json['full_name']?.toString() ?? 'Worker',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      profileImageUrl: json['profile_image_url'],
      bio: json['bio'],
      experienceYears: json['experience_years'] ?? 0,
      ratingAvg: double.tryParse(json['rating_avg'].toString()) ?? 0.0,
      totalReviews: json['total_reviews'] ?? 0,
      serviceArea: json['service_area'],
      isAvailable: json['is_available'] ?? true,
      services:
          (json['services'] as List<dynamic>?)
              ?.map((s) => WorkerServiceItem.fromJson(s))
              .toList() ??
          [],
      createdAt: json['created_at']?.toString(),
    );
  }
}

class WorkerServiceItem {
  final int serviceId;
  final String? serviceName;
  final double? hourlyRate;

  WorkerServiceItem({
    required this.serviceId,
    this.serviceName,
    this.hourlyRate,
  });

  factory WorkerServiceItem.fromJson(Map<String, dynamic> json) {
    return WorkerServiceItem(
      serviceId: json['service_id'],
      serviceName: json['service_name'],
      hourlyRate: json['hourly_rate'] != null
          ? double.tryParse(json['hourly_rate'].toString())
          : null,
    );
  }
}
