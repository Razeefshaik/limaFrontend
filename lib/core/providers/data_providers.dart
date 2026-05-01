import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/individual_leave_stats.dart';
import 'package:lima/core/models/on_leave_health.dart';
import 'package:lima/core/models/subordinate_leave_summary.dart';
import '../api/api_service.dart';
import '../models/health_report.dart';
import '../models/leave_request.dart';
import '../models/user.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService(ref));

// --- Leave Providers ---
final myLeaveHistoryProvider = FutureProvider.autoDispose<List<LeaveRequest>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getMyLeaveHistory();
});

final allLeaveRequestsProvider = FutureProvider.autoDispose<List<LeaveRequest>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getAllLeaveRequests();
});

final pendingLeavesForMeProvider = FutureProvider.autoDispose<List<LeaveRequest>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getPendingLeavesForMe();
});

final finalizedLeavesForMyTeamProvider = FutureProvider.autoDispose<List<LeaveRequest>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getFinalizedLeavesForMyTeam();
});

// --- User Providers ---
final pendingUsersProvider = FutureProvider.autoDispose<List<UserInfo>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getPendingVerificationUsers();
});

final userProfileProvider = FutureProvider.autoDispose<UserInfo>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getCurrentUserProfile();
});

final currentActiveLeaveProvider = FutureProvider.autoDispose<LeaveRequest?>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getCurrentActiveLeave();
});

final subordinateLeaveSummaryProvider = FutureProvider.autoDispose<List<SubordinateLeaveSummary>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getSubordinateLeaveSummary();
});

final onLeaveHealthProvider = FutureProvider.autoDispose<OnLeaveHealthSummary>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getOnLeaveHealthSummary();
});

final individualLeaveStatsProvider = FutureProvider.autoDispose<List<IndividualLeaveStats>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getIndividualLeaveStats();
});