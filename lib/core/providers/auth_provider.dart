import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
//import 'package:lima/core/utils/constants.dart';
import '../../utils/constants.dart';
import '../models/subordinate_leave_summary.dart';
import '../models/user.dart';
import 'data_providers.dart';


@immutable
class AuthState {
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;
  final String? rank; // Changed from role

  const AuthState({ this.isLoading = false, this.error, this.isAuthenticated = false, this.rank, });

  AuthState copyWith({ bool? isLoading, String? error, bool? isAuthenticated, String? rank, }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      rank: rank ?? this.rank,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final _storage = const FlutterSecureStorage();
  final Duration _timeoutDuration = const Duration(seconds: 30);

  AuthNotifier() : super(const AuthState()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    state = state.copyWith(isLoading: true);
    final token = await _storage.read(key: 'token');
    final rank = await _storage.read(key: 'rank'); // Changed from role
    if (token != null && rank != null) {
      state = state.copyWith(isAuthenticated: true, rank: rank, isLoading: false);
    } else {
      state = state.copyWith(isAuthenticated: false, isLoading: false);
    }
  }

  String _extractErrorMessage(String body) {
    try {
      final decoded = json.decode(body);
      return decoded['message'] ?? body;
    } catch (_) { return body; }
  }

  Future<void> login(String armyId, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await http.post(
        Uri.parse("$BASE_URL/auth/login"),
        headers: { "Content-Type": "application/json", 'ngrok-skip-browser-warning': 'true' },
        body: jsonEncode({ "armyId": armyId, "password": password, }),
      ).timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _storage.write(key: 'token', value: data['token']);
        await _storage.write(key: 'rank', value: data['rank']); // Changed from role
        state = state.copyWith( isLoading: false, isAuthenticated: true, rank: data['rank'], );
      } else {
        final errorMsg = _extractErrorMessage(response.body);
        state = state.copyWith(error: errorMsg, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(error: "Connection error: $e", isLoading: false);
    }
  }

  Future<bool> signup({ required String name, required String email, required String armyId, required String password, required Rank rank, required Bty bty, String? secretKey, }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await http.post(
        Uri.parse("$BASE_URL/auth/signup"),
        headers: { "Content-Type": "application/json", 'ngrok-skip-browser-warning': 'true' },
        body: jsonEncode({
          "name": name, "email": email, "armyId": armyId,
          "password": password,
          "rank": rank.toString().split('.').last, // Changed from role
          "bty": bty.toString().split('.').last,   // Changed from team
          "secretKey": secretKey,
        }),
      ).timeout(_timeoutDuration);

      if (response.statusCode == 200) {
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        final errorMsg = _extractErrorMessage(response.body);
        state = state.copyWith(error: errorMsg, isLoading: false);
        return false;
      }
    } catch (e) {
      state = state.copyWith(error: "Connection error: $e", isLoading: false);
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    state = const AuthState(isAuthenticated: false);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});