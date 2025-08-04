import 'dart:convert';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:lima/core/providers/auth_provider.dart';
//import 'package:lima/core/utils/constants.dart';
import '../../utils/constants.dart';
import '../models/health_report.dart';
import '../models/leave_request.dart';
import '../models/on_leave_health.dart';
import '../models/on_leave_health_summary.dart';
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

      // Automatic logout on expired/invalid token
      if (response.statusCode == 401 || response.statusCode == 403) {
        _ref.read(authProvider.notifier).logout();
        throw Exception('Your session has expired. Please log in again.');
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('An error occurred: ${response.body}');
      }

      return response;
    } on TimeoutException {
      throw Exception('The connection timed out. Please try again.');
    } catch (e) {
      // Re-throw any other exceptions
      rethrow;
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: 'token');
    print('--- API Call --- Token: $token');
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      'ngrok-skip-browser-warning': 'true'
    };
  }

  // --- User Verification Methods ---
  Future<List<UserInfo>> getPendingVerificationUsers() async {
    final url = Uri.parse('$_baseUrl/users/pending-verification');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => UserInfo.fromJson(json)).toList();
  }

  Future<void> verifyUser(String armyId) async {
    final url = Uri.parse('$_baseUrl/users/verify/$armyId');
    final headers = await _getHeaders();
    await _makeRequest(http.get(url, headers: headers));
  }

  // --- On Leave Methods ---
  Future<bool> isOnLeave() async {
    final url = Uri.parse('$_baseUrl/leave/is-on-leave');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    return response.body.toLowerCase() == 'true';
  }

  Future<List<OnLeaveHealth>> getOnLeaveSoldiersHealth() async {
    final url = Uri.parse('$_baseUrl/health/on-leave-soldiers');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => OnLeaveHealth.fromJson(json)).toList();
  }

  // --- Analytics Methods ---
  Future<List<SubordinateLeaveSummary>> getSubordinateLeaveSummary() async {
    final url = Uri.parse('$_baseUrl/analytics/subordinate-leave-summary');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => SubordinateLeaveSummary.fromJson(json)).toList();
  }

  Future<OnLeaveHealthSummary> getOnLeaveHealthSummary() async {
    final url = Uri.parse('$_baseUrl/analytics/on-leave-health-summary');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    return OnLeaveHealthSummary.fromJson(json.decode(response.body));
  }

  Future<List<LeaveRequest>> getLeavesInLastDays(int days) async {
    final url = Uri.parse('$_baseUrl/analytics/leaves-in-last-days/$days');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => LeaveRequest.fromJson(json)).toList();
  }

  // --- NEW METHOD ---
  Future<UserInfo> getCurrentUserProfile() async {
    final url = Uri.parse('$_baseUrl/users/me');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    return UserInfo.fromJson(json.decode(response.body));
  }

  // --- Leave Methods ---
  Future<void> applyForLeave({ required DateTime fromDate, required DateTime toDate, required String reason, }) async {
    final url = Uri.parse('$_baseUrl/leave/apply');
    final headers = await _getHeaders();
    final body = json.encode({
      'fromDate': fromDate.toIso8601String().substring(0, 10),
      'toDate': toDate.toIso8601String().substring(0, 10),
      'reason': reason,
    });
    await _makeRequest(http.post(url, headers: headers, body: body));
  }

  Future<List<LeaveRequest>> getMyLeaveHistory() async {
    final url = Uri.parse('$_baseUrl/leave/my-requests');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => LeaveRequest.fromJson(json)).toList();
  }

  Future<List<LeaveRequest>> getAllLeaveRequests() async {
    final url = Uri.parse('$_baseUrl/leave/all');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => LeaveRequest.fromJson(json)).toList();
  }

  Future<List<LeaveRequest>> getPendingLeavesForMe() async {
    final url = Uri.parse('$_baseUrl/leave/pending-for-me');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => LeaveRequest.fromJson(json)).toList();
  }

  Future<void> approveLeave(int leaveId) async {
    final url = Uri.parse('$_baseUrl/leave/approve/$leaveId');
    final headers = await _getHeaders();
    await _makeRequest(http.post(url, headers: headers));
  }

  Future<void> rejectLeave(int leaveId) async {
    final url = Uri.parse('$_baseUrl/leave/reject/$leaveId');
    final headers = await _getHeaders();
    await _makeRequest(http.post(url, headers: headers));
  }

  Future<List<LeaveRequest>> getFinalizedLeavesForMyTeam() async {
    final url = Uri.parse('$_baseUrl/leave/finalized-for-my-team');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => LeaveRequest.fromJson(json)).toList();
  }

  // --- Health Methods ---
  Future<void> submitHealthReport({ required HealthStatus status, String? symptoms, }) async {
    final url = Uri.parse('$_baseUrl/health/submit');
    final headers = await _getHeaders();
    final body = json.encode({
      'reportDate': DateTime.now().toIso8601String().substring(0, 10),
      'status': status.name,
      'symptoms': symptoms,
    });
    await _makeRequest(http.post(url, headers: headers, body: body));
  }

  Future<List<HealthReport>> getUnitHealthReports() async {
    final url = Uri.parse('$_baseUrl/health/all');
    final headers = await _getHeaders();
    final response = await _makeRequest(http.get(url, headers: headers));
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => HealthReport.fromJson(json)).toList();
  }
}