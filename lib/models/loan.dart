class Loan {
  final int? id;
  final int facilityId;
  final String userId;
  final String userEmail;
  final String status; // pending, approved, rejected, returned, verified
  final DateTime? borrowDate;
  final String? startTime; // format 'HH:mm'
  final String? endTime; // format 'HH:mm'
  final String reason;
  final DateTime? requestedAt;
  final DateTime? approvedAt;
  final DateTime? returnedAt;
  final DateTime? verifiedAt;
  final String? facilityName; // hasil join ke tabel facilities
  final String? facilityCategory; // hasil join ke tabel facilities

  Loan({
    this.id,
    required this.facilityId,
    required this.userId,
    required this.userEmail,
    this.status = 'pending',
    this.borrowDate,
    this.startTime,
    this.endTime,
    this.reason = '',
    this.requestedAt,
    this.approvedAt,
    this.returnedAt,
    this.verifiedAt,
    this.facilityName,
    this.facilityCategory,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: json['id'] as int?,
      facilityId: json['facility_id'] as int,
      userId: json['user_id'] as String,
      userEmail: json['user_email'] as String,
      status: json['status'] as String,
      borrowDate: json['borrow_date'] != null
          ? DateTime.parse(json['borrow_date'] as String)
          : null,
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      reason: json['reason'] as String? ?? '',
      requestedAt: json['requested_at'] != null
          ? DateTime.parse(json['requested_at'] as String)
          : null,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      returnedAt: json['returned_at'] != null
          ? DateTime.parse(json['returned_at'] as String)
          : null,
      verifiedAt: json['verified_at'] != null
          ? DateTime.parse(json['verified_at'] as String)
          : null,
      // hasil join: select('*, facilities(name, category)')
      facilityName: json['facilities'] != null
          ? json['facilities']['name'] as String?
          : null,
      facilityCategory: json['facilities'] != null
          ? json['facilities']['category'] as String?
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'facility_id': facilityId,
      'user_id': userId,
      'user_email': userEmail,
      'status': status,
      if (borrowDate != null)
        'borrow_date':
            '${borrowDate!.year.toString().padLeft(4, '0')}-${borrowDate!.month.toString().padLeft(2, '0')}-${borrowDate!.day.toString().padLeft(2, '0')}',
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      'reason': reason,
    };
  }
}
