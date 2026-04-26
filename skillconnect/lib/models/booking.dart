// SkillConnect — Booking Model
// UPDATED: workerPhone + workerEmail added for contact details after acceptance.

enum BookingStatus { requested, accepted, rejected, completed, cancelled }

class Booking {
  final int id;
  final int customerId;
  final int workerId;
  final int? serviceId;        // NULLABLE now for job applications
  final BookingStatus status;
  final String bookingType;
  final String startDate;
  final String? endDate;
  final String? scheduledTime;
  final String address;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final String? workerName;
  final String? workerImageUrl;
  final String? workerPhone;   // NEW — shown after booking accepted
  final String? workerEmail;   // NEW — shown after booking accepted
  final String? serviceName;
  final double? workerRating;
  final int? price;
  final bool isViewedByCustomer;
  final bool isViewedByWorker;
  final String? completionCode;
  final bool isReviewed;

  Booking({
    required this.id,
    required this.customerId,
    required this.workerId,
    this.serviceId,
    required this.status,
    required this.bookingType,
    required this.startDate,
    this.endDate,
    this.scheduledTime,
    required this.address,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.workerName,
    this.workerImageUrl,
    this.workerPhone,
    this.workerEmail,
    this.serviceName,
    this.workerRating,
    this.price,
    this.isViewedByCustomer = true,
    this.isViewedByWorker = true,
    this.completionCode,
    this.isReviewed = false,
  });

  static BookingStatus _parseStatus(String s) {
    switch (s.toLowerCase()) {
      case 'accepted':  return BookingStatus.accepted;
      case 'rejected':  return BookingStatus.rejected;
      case 'completed': return BookingStatus.completed;
      case 'cancelled': return BookingStatus.cancelled;
      default:          return BookingStatus.requested;
    }
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    final w = json['worker'] as Map<String, dynamic>?;
    final s = json['service'] as Map<String, dynamic>?;
    return Booking(
      id: json['id'],
      customerId: json['customer_id'],
      workerId: json['worker_id'],
      serviceId: json['service_id'],
      status: _parseStatus(json['status'] ?? 'requested'),
      bookingType: json['booking_type'] ?? 'one_time',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'],
      scheduledTime: json['scheduled_time'],
      address: json['address'] ?? 'No address',
      notes: json['notes'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      price: json['price'],
      isViewedByCustomer: json['is_viewed_by_customer'] ?? true,
      isViewedByWorker: json['is_viewed_by_worker'] ?? true,
      completionCode: json['completion_code'],
      isReviewed: json['is_reviewed'] ?? false,
      workerName: w?['full_name'] ?? 'Worker',
      workerImageUrl: w?['profile_image_url'],
      workerPhone: w?['phone'],
      workerEmail: w?['email'],
      workerRating: (w?['rating_avg'] != null) ? (w!['rating_avg'] as num).toDouble() : 0.0,
      serviceName: s?['name'] ?? 'Application Task',
    );
  }
}