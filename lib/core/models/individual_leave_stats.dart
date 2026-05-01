import 'package:lima/core/models/user.dart';

class IndividualLeaveStats {
  final UserInfo subordinate;
  final int totalLeaveDaysTakenThisYear;
  final int maxLeaveDaysPerYear;
  final int leaveDaysRemainingThisYear;

  IndividualLeaveStats({
    required this.subordinate,
    required this.totalLeaveDaysTakenThisYear,
    required this.maxLeaveDaysPerYear,
    required this.leaveDaysRemainingThisYear,
  });

  factory IndividualLeaveStats.fromJson(Map<String, dynamic> json) {
    return IndividualLeaveStats(
      subordinate: UserInfo.fromJson(json['subordinate']),
      totalLeaveDaysTakenThisYear: json['totalLeaveDaysTakenThisYear'],
      maxLeaveDaysPerYear: json['maxLeaveDaysPerYear'],
      leaveDaysRemainingThisYear: json['leaveDaysRemainingThisYear'],
    );
  }
}