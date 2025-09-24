import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/auth_service.dart';
import '../models/user_model.dart';

// Auth state
class AuthState {
  final User? user;
  final UserModel? userModel;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.userModel,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    User? user,
    UserModel? userModel,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      userModel: userModel ?? this.userModel,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  bool get isAuthenticated => user != null;
}

// Auth provider
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState()) {
    // Listen to auth state changes
    _authService.authStateChanges.listen((user) {
      if (user != null) {
        _loadUserModel(user.uid);
      } else {
        state = state.copyWith(user: null, userModel: null);
      }
    });
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _authService.signInWithEmail(email, password);
      if (user != null) {
        await _loadUserModel(user.uid);
      }
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to sign in: $e',
      );
    }
  }

  Future<void> signUpWithEmail(String email, String password, String displayName) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _authService.signUpWithEmail(email, password, displayName);
      if (user != null) {
        await _loadUserModel(user.uid);
      }
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to sign up: $e',
      );
    }
  }

  Future<void> signInAnonymously() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _authService.signInAnonymously();
      if (user != null) {
        await _loadUserModel(user.uid);
      }
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to sign in anonymously: $e',
      );
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    
    try {
      await _authService.signOut();
      state = const AuthState();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to sign out: $e',
      );
    }
  }

  Future<void> _loadUserModel(String uid) async {
    try {
      final userModel = await _authService.getUserModel(uid);
      state = state.copyWith(
        user: _authService.currentUser,
        userModel: userModel,
      );
    } catch (e) {
      print('Error loading user model: $e');
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

// User model provider
final userModelProvider = Provider<UserModel?>((ref) {
  return ref.watch(authProvider).userModel;
});