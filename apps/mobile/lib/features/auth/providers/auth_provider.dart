import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/api_client.dart';

class AuthState {
  final Map<String, dynamic>? user;
  final String? accessToken;
  final bool isAuthenticated;

  AuthState({
    this.user,
    this.accessToken,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    Map<String, dynamic>? user,
    String? accessToken,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      accessToken: accessToken ?? this.accessToken,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    return AuthState();
  }

  void setAuth(Map<String, dynamic> user, String accessToken) {
    state = state.copyWith(
      user: user,
      accessToken: accessToken,
      isAuthenticated: true,
    );
  }

  void updateUser(Map<String, dynamic> user) {
    state = state.copyWith(user: user);
  }

  void logout() {
    state = AuthState();
  }

  Future<void> hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accessToken');
      if (token != null && token.isNotEmpty && token != 'mock-jwt-token') {
        final res = await api.get('/auth/me');
        if (res.data['success'] == true) {
          final userData = res.data['data'] is Map<String, dynamic>
              ? res.data['data'] as Map<String, dynamic>
              : (res.data['data']?['user'] as Map<String, dynamic>? ?? {});
          setAuth(userData, token);
          debugPrint('Auth hydrated successfully for user: ${userData['email']}');
          return;
        }
      }
    } catch (e) {
      debugPrint('Auth hydration failed or offline: $e');
    }
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
