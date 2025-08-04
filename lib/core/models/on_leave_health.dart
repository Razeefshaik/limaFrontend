// lib/core/models/on_leave_health.dart
import 'package:lima/core/models/health_report.dart';
import 'package:lima/core/models/user.dart';

class OnLeaveHealth {
  final UserInfo soldier;
  final List<HealthReport> healthReports;

  OnLeaveHealth({required this.soldier, required this.healthReports});

  factory OnLeaveHealth.fromJson(Map<String, dynamic> json) {
    var reportsList = json['healthReports'] as List;
    List<HealthReport> reports = reportsList.map((i) => HealthReport.fromJson(i)).toList();

    return OnLeaveHealth(
      soldier: UserInfo.fromJson(json['soldier']),
      healthReports: reports,
    );
  }
}