import 'package:lima/core/models/user.dart';

//import 'package.lima/core/models/user.dart';

class SubordinateLeaveSummary {
  final UserInfo subordinate;
  final int totalLeavesTaken;
  final DateTime? lastLeaveEndDate;
  final bool isCurrentlyOnLeave;

  SubordinateLeaveSummary({
    required this.subordinate,
    required this.totalLeavesTaken,
    this.lastLeaveEndDate,
    required this.isCurrentlyOnLeave,
  });

  factory SubordinateLeaveSummary.fromJson(Map<String, dynamic> json) {
    return SubordinateLeaveSummary(
      subordinate: UserInfo.fromJson(json['subordinate']),
      totalLeavesTaken: json['totalLeavesTaken'],
      lastLeaveEndDate: json['lastLeaveEndDate'] != null ? DateTime.parse(json['lastLeaveEndDate']) : null,
        isCurrentlyOnLeave: json['isCurrentlyOnLeave'] ?? false,
    );
  }
}