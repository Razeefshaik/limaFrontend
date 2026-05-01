import 'dart:convert';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:lima/core/providers/auth_provider.dart';
//import 'package:lima/core/utils/constants.dart';
import '../../utils/constants.dart';
import '../models/health_report.dart';
import '../models/individual_leave_stats.dart';
import '../models/leave_request.dart';
import '../models/on_leave_health.dart';
import '../models/subordinate_leave_summary.dart';
import '../models/user.dart';

class ApiService {
  final String _baseUrl = BASE_URL;
  final _storage = const FlutterSecureStorage();
  final Duration _timeoutDuration = const Duration(seconds: 30);
  final Ref _ref;

  ApiService(this._ref);

  Future<http.Response> _makeRequest(Future<http.Response> requestFunction) async {
    try {
      final response = await requestFunction.timeout(_timeoutDuration);
      if (response.statusCode == 401 || response.statusCode == 403) {
        _ref.read(authProvider.notifier).logout();
        throw Exception('Your session has expired. Please log in again.');
      }
      if (response.headers['content-type']?.contains('text/html') ?? false) {
        throw Exception('Received an unexpected response from the server.');
      }
      return response;
    } on TimeoutException {
      throw Exception('The connection timed out. Please try again.');
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: 'token');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      'ngrok-skip-browser-warning': 'true'
    };
  }

  // --- User and Profile Methods ---
  Future<List<UserInfo>> getPendingVerificationUsers() async {
    final url = Uri.parse('$_baseUrl/users/pending-verification');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => UserInfo.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load pending users.');
    }
  }

  Future<void> verifyUser(String armyId) async {
    final url = Uri.parse('$_baseUrl/users/verify/$armyId');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode != 200) {
      throw Exception('Failed to verify user.');
    }
  }

  Future<UserInfo> getCurrentUserProfile() async {
    final url = Uri.parse('$_baseUrl/users/me');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      return UserInfo.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load user profile.');
    }
  }

  Future<void> updateFcmToken(String token) async {
    final url = Uri.parse('$_baseUrl/users/update-fcm-token');
    final headers = await _getHeaders();
    final body = json.encode({'token': token});
    final response = await _makeRequest(http.post(url, headers: headers, body: body));
    if (response.statusCode != 200) {
      print("Failed to update FCM token, but continuing silently.");
    }
  }

  // --- Emergency Alert ---
  Future<void> triggerEmergencyAlert() async {
    final url = Uri.parse('$_baseUrl/alert/trigger');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.post(url, headers: headers));
    if (response.statusCode != 200) {
      throw Exception('Failed to send emergency alert.');
    }
  }
  // --- Leave Methods ---
  Future<void> applyForLeave({ required DateTime fromDate, required DateTime toDate, required String reason, required String location}) async {
    final url = Uri.parse('$_baseUrl/leave/apply');
    final headers = await _getHeaders();
    final body = json.encode({
      'fromDate': fromDate.toIso8601String().substring(0, 10),
      'toDate': toDate.toIso8601String().substring(0, 10),
      'reason': reason,
      'location': location,
    });
    final response = await _makeRequest(http.post(url, headers: headers, body: body));
    if (response.statusCode != 200) {
      throw Exception('Failed to apply for leave.');
    }
  }

  Future<void> updateLeaveLocation(int leaveId, String newLocation) async {
    final url = Uri.parse('$_baseUrl/leave/$leaveId/location');
    final headers = await _getHeaders();
    final body = json.encode({'newLocation': newLocation});
    final response = await _makeRequest(http.put(url, headers: headers, body: body));
    if (response.statusCode != 200) {
      throw Exception('Failed to update leave location.');
    }
  }

  Future<List<LeaveRequest>> getMyLeaveHistory() async {
    final url = Uri.parse('$_baseUrl/leave/my-requests');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => LeaveRequest.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load leave history.');
    }
  }

  Future<List<LeaveRequest>> getAllLeaveRequests() async {
    final url = Uri.parse('$_baseUrl/leave/all');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => LeaveRequest.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load all leave requests.');
    }
  }

  Future<List<IndividualLeaveStats>> getUsersCompletedLeave(int days) async {
    final url = Uri.parse('$_baseUrl/analytics/users-completed-leave/$days');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => IndividualLeaveStats.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load users with completed leave.');
    }
  }
  Future<List<LeaveRequest>> getPendingLeavesForMe() async {
    final url = Uri.parse('$_baseUrl/leave/pending-for-me');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => LeaveRequest.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load pending leaves for you.');
    }
  }

  Future<void> approveLeave(int leaveId, String remarks) async {
    final url = Uri.parse('$_baseUrl/leave/approve/$leaveId');
    final headers = await _getHeaders();
    final body = json.encode({'remarks': remarks});
    final response = await _makeRequest(http.post(url, headers: headers, body: body));
    if (response.statusCode != 200) {
      throw Exception('Failed to approve leave.');
    }
  }

  Future<List<LeaveRequest>> getLeaveHistoryForSubordinate(String armyId) async {
    final url = Uri.parse('$_baseUrl/leave/history/$armyId');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => LeaveRequest.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load leave history for subordinate.');
    }
  }

  Future<void> rejectLeave(int leaveId, String remarks) async {
    final url = Uri.parse('$_baseUrl/leave/reject/$leaveId');
    final headers = await _getHeaders();
    final body = json.encode({'remarks': remarks}); // Send remarks in the body
    final response = await _makeRequest(http.post(url, headers: headers, body: body));
    if (response.statusCode != 200) {
      throw Exception('Failed to reject leave.');
    }
  }

  Future<List<LeaveRequest>> getFinalizedLeavesForMyTeam() async {
    final url = Uri.parse('$_baseUrl/leave/finalized-for-my-team');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => LeaveRequest.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load finalized leaves for your team.');
    }
  }

  // --- Health Methods ---
  Future<void> submitHealthReport({ required HealthStatus status, String? symptoms, }) async {
    final url = Uri.parse('$_baseUrl/health/submit');
    final headers = await _getHeaders();
    final body = json.encode({
      'reportDate': DateTime.now().toIso8601String().substring(0, 10),
      'status': status.toString().split('.').last,
      'symptoms': symptoms,
    });
    final response = await _makeRequest(http.post(url, headers: headers, body: body));
    if (response.statusCode != 200) {
      throw Exception('Failed to submit health report.');
    }
  }

  Future<LeaveRequest?> getCurrentActiveLeave() async {
    final url = Uri.parse('$_baseUrl/leave/current-active');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      return LeaveRequest.fromJson(json.decode(response.body));
    } else if (response.statusCode == 204) {
      return null; // 204 No Content means no active leave
    } else {
      throw Exception('Failed to check active leave status.');
    }
  }

  Future<List<SubordinateLeaveSummary>> getSubordinateLeaveSummary() async {
    final url = Uri.parse('$_baseUrl/analytics/subordinate-leave-summary');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => SubordinateLeaveSummary.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load subordinate leave summary.');
    }
  }

  Future<OnLeaveHealthSummary> getOnLeaveHealthSummary() async {
    final url = Uri.parse('$_baseUrl/analytics/on-leave-health-summary');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      return OnLeaveHealthSummary.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load on-leave health summary.');
    }
  }

  Future<List<UserInfo>> getUsersWithoutLeave(int days) async {
    final url = Uri.parse('$_baseUrl/analytics/users-without-leave/$days');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => UserInfo.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load users without leave.');
    }
  }

  Future<void> addLegacyLeave({
    required String armyId,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
    required String location,
  }) async {
    final url = Uri.parse('$_baseUrl/leave/add-legacy');
    final headers = await _getHeaders();
    final body = json.encode({
      'armyId': armyId,
      'fromDate': fromDate.toIso8601String().substring(0, 10),
      'toDate': toDate.toIso8601String().substring(0, 10),
      'reason': reason,
      'location': location,
    });
    final response = await _makeRequest(http.post(url, headers: headers, body: body));
    if (response.statusCode != 200) {
      throw Exception('Failed to add legacy leave record.');
    }
  }
  Future<UserInfo?> findUserByArmyId(String armyId) async { // Return a nullable UserInfo
    final url = Uri.parse('$_baseUrl/users/find/$armyId');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));

    if (response.statusCode == 200) {
      return UserInfo.fromJson(json.decode(response.body));
    } else if (response.statusCode == 404) {
      // If the server returns 404, it means the user was not found.
      return null;
    } else {
      throw Exception('Failed to find user.');
    }
  }

  Future<void> transferUserBty(String armyId, Bty newBty) async {
    final url = Uri.parse('$_baseUrl/users/$armyId/transfer-bty');
    final headers = await _getHeaders();
    final body = json.encode({'newBty': newBty.toString().split('.').last});
    final response = await _makeRequest(http.put(url, headers: headers, body: body));
    if (response.statusCode != 200) {
      throw Exception('Failed to transfer user.');
    }
  }

  Future<List<LeaveRequest>> getLeavesInLastDays(int days) async {
    final url = Uri.parse('$_baseUrl/analytics/leaves-in-last-days/$days');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => LeaveRequest.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load leaves by last days.');
    }
  }

  Future<List<IndividualLeaveStats>> getIndividualLeaveStats() async {
    final url = Uri.parse('$_baseUrl/analytics/individual-leave-stats');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => IndividualLeaveStats.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load individual leave stats.');
    }
  }

  Future<void> modifyActiveLeave(int leaveId, DateTime newToDate, String remarks) async {
    final url = Uri.parse('$_baseUrl/leave/$leaveId/modify');
    final headers = await _getHeaders();
    final body = json.encode({
      'newToDate': newToDate.toIso8601String().substring(0, 10),
      'remarks': remarks,
    });
    final response = await _makeRequest(http.put(url, headers: headers, body: body));
    if (response.statusCode != 200) {
      throw Exception('Failed to modify leave.');
    }
  }

  Future<void> deleteOwnAccount() async {
    final url = Uri.parse('$_baseUrl/users/me');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.delete(url, headers: headers));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete account.');
    }
  }
}