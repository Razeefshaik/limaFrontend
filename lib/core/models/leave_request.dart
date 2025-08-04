import 'package:lima/core/models/user.dart';

enum LeaveStatus { PENDING, APPROVED, REJECTED }

class LeaveRequest {
  final int id;
  final DateTime fromDate;
  final DateTime toDate;
  final String reason;
  final UserInfo user;
  final LeaveStatus status;
  final Rank? pendingWithRank;
  final Bty? pendingWithBty;
  final bool approvedByJCO;
  final bool approvedByBC;
  final bool approvedByCO;
  final String? rejectedById;

  const LeaveRequest({
    required this.id,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    required this.user,
    required this.status,
    this.pendingWithRank,
    this.pendingWithBty,
    required this.approvedByJCO,
    required this.approvedByBC,
    required this.approvedByCO,
    this.rejectedById,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    return LeaveRequest(
      id: json['id'],
      fromDate: DateTime.parse(json['fromDate']),
      toDate: DateTime.parse(json['toDate']),
      reason: json['reason'],
      user: UserInfo.fromJson(json['user']),
      status: LeaveStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => LeaveStatus.PENDING),
      pendingWithRank: json['pendingWithRank'] != null ? Rank.values.firstWhere((e) => e.name == json['pendingWithRank']) : null,
      pendingWithBty: json['pendingWithBty'] != null ? Bty.values.firstWhere((e) => e.name == json['pendingWithBty']) : null,
      approvedByJCO: json['approvedByJCO'] ?? false,
      approvedByBC: json['approvedByBC'] ?? false,
      approvedByCO: json['approvedByCO'] ?? false,
      rejectedById: json['rejectedById'],
    );
  }
}