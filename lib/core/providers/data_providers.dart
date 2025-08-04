import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/on_leave_health.dart';
import 'package:lima/core/models/subordinate_leave_summary.dart';
import '../api/api_service.dart';
import '../models/health_report.dart';
import '../models/leave_request.dart';
import '../models/on_leave_health_summary.dart';
import '../models/user.dart';

// --- THIS MUST BE DEFINED FIRST ---
final apiServiceProvider = Provider<ApiService>((ref) => ApiService(ref));
// ------------------------------------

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

// --- Health Providers ---
final unitHealthReportsProvider = FutureProvider.autoDispose<List<HealthReport>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getUnitHealthReports();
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

// --- On Leave Providers ---
final isOnLeaveProvider = FutureProvider.autoDispose<bool>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.isOnLeave();
});

// --- Analytics Providers ---
final subordinateLeaveSummaryProvider = FutureProvider.autoDispose<List<SubordinateLeaveSummary>>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getSubordinateLeaveSummary();
});

final onLeaveHealthProvider = FutureProvider.autoDispose<OnLeaveHealthSummary>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getOnLeaveHealthSummary();
});