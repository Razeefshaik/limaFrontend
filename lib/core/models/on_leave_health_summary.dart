import 'package:lima/core/models/health_report.dart';
import 'package:lima/core/models/leave_request.dart';
import 'package:lima/core/models/user.dart';

class OnLeavePersonnel {
  final UserInfo soldier;
  final LeaveRequest currentLeave;
  final HealthReport? latestHealthReport;

  OnLeavePersonnel({
    required this.soldier,
    required this.currentLeave,
    this.latestHealthReport,
  });

  factory OnLeavePersonnel.fromJson(Map<String, dynamic> json) {
    return OnLeavePersonnel(
      soldier: UserInfo.fromJson(json['soldier']),
      currentLeave: LeaveRequest.fromJson(json['currentLeave']),
      latestHealthReport: json['latestHealthReport'] != null
          ? HealthReport.fromJson(json['latestHealthReport'])
          : null,
    );
  }
}

class OnLeaveHealthSummary {
  final int totalOnLeave;
  final int fitToday;
  final int notFitToday;
  final List<OnLeavePersonnel> onLeavePersonnel;

  OnLeaveHealthSummary({
    required this.totalOnLeave,
    required this.fitToday,
    required this.notFitToday,
    required this.onLeavePersonnel,
  });

  factory OnLeaveHealthSummary.fromJson(Map<String, dynamic> json) {
    var personnelList = json['onLeavePersonnel'] as List;
    List<OnLeavePersonnel> personnel = personnelList.map((i) => OnLeavePersonnel.fromJson(i)).toList();

    return OnLeaveHealthSummary(
      totalOnLeave: json['totalOnLeave'],
      fitToday: json['fitToday'],
      notFitToday: json['notFitToday'],
      onLeavePersonnel: personnel,
    );
  }
}