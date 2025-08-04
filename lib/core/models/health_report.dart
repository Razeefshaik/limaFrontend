import 'package:flutter/foundation.dart';

enum HealthStatus { FIT, UNFIT, LIGHT_DUTY }

@immutable
class HealthReport {
  final int id;
  final String armyId;
  final DateTime reportDate;
  final HealthStatus status;
  final String? symptoms;

  const HealthReport({
    required this.id,
    required this.armyId,
    required this.reportDate,
    required this.status,
    this.symptoms,
  });

  factory HealthReport.fromJson(Map<String, dynamic> json) {
    return HealthReport(
      id: json['id'],
      armyId: json['armyId'],
      reportDate: DateTime.parse(json['reportDate']),
      status: HealthStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => HealthStatus.FIT),
      symptoms: json['symptoms'],
    );
  }
}