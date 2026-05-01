import 'package:lima/core/models/user.dart';

enum LeaveStatus { PENDING, APPROVED, REJECTED }

class LeaveRequest {
  final int id;
  final DateTime fromDate;
  final DateTime toDate;
  final String reason;
  final String location;
  final int duration;
  final UserInfo user;
  final LeaveStatus status;
  final Rank? pendingWithRank;
  final Bty? pendingWithBty;
  final bool approvedByBishop;
  final bool approvedByKnight;
  final bool approvedByRook;
  final bool approvedByQueen;
  final bool approvedByKing;
  final String? rejectedById;
  final DateTime dateApplied;
  final String? remarks;

  const LeaveRequest({
    required this.id,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    required this.location,
    required this.duration,
    required this.user,
    required this.status,
    this.pendingWithRank,
    this.pendingWithBty,
    required this.approvedByBishop,
    required this.approvedByKnight,
    required this.approvedByRook,
    required this.approvedByQueen,
    required this.approvedByKing,
    this.rejectedById,
    required this.dateApplied,
    this.remarks,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    return LeaveRequest(
      id: json['id'],
      fromDate: DateTime.parse(json['fromDate']),
      toDate: DateTime.parse(json['toDate']),
      reason: json['reason'] ?? 'N/A',
      location: json['location'] ?? 'N/A',
      duration: json['duration'] ?? 0,
      user: UserInfo.fromJson(json['user']),
      status: LeaveStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => LeaveStatus.PENDING),
      pendingWithRank: json['pendingWithRank'] != null ? Rank.values.firstWhere((e) => e.name == json['pendingWithRank']) : null,
      pendingWithBty: json['pendingWithBty'] != null ? Bty.values.firstWhere((e) => e.name == json['pendingWithBty']) : null,
      approvedByBishop: json['approvedByBishop'] ?? false,
      approvedByKnight: json['approvedByKnight'] ?? false,
      approvedByRook: json['approvedByRook'] ?? false,
      approvedByQueen: json['approvedByQueen'] ?? false,
      approvedByKing: json['approvedByKing'] ?? false,
      rejectedById: json['rejectedById'],
      dateApplied: DateTime.parse(json['dateApplied']),
      remarks: json['remarks'],
    );
  }
}