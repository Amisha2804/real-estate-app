import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/local_storage.dart';
import '../data/auth_repository.dart';
import '../domain/user_model.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final bool isSubmitting;
  final String? error;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isSubmitting = false,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        error: clearError ? null : (error ?? this.error),
      );
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repo, this._storage) : super(const AuthState()) {
    _bootstrap();
  }

  final AuthRepository _repo;
  final LocalStorage _storage;

  Future<void> _bootstrap() async {
    if (!_storage.isLoggedIn) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }
    try {
      final user = await _repo.me();
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      await _storage.clearTokens();
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({String? email, String? phone, required String password}) =>
      _run(() => _repo.login(email: email, phone: phone, password: password));

  Future<bool> register({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) =>
      _run(() => _repo.register(fullName: fullName, phone: phone, email: email, password: password));

  Future<String?> sendOtp(String phone) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final code = await _repo.sendOtp(phone);
      state = state.copyWith(isSubmitting: false);
      return code;
    } on DioException catch (e) {
      state = state.copyWith(isSubmitting: false, error: _msg(e));
      return null;
    }
  }

  Future<bool> verifyOtp(String phone, String code, {String? fullName}) =>
      _run(() => _repo.verifyOtp(phone, code, fullName: fullName));

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<bool> _run(Future<UserModel> Function() action) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final user = await action();
      state = state.copyWith(
        isSubmitting: false,
        status: AuthStatus.authenticated,
        user: user,
      );
      return true;
    } on DioException catch (e) {
      state = state.copyWith(isSubmitting: false, error: _msg(e));
      return false;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: 'Something went wrong');
      return false;
    }
  }

  String _msg(DioException e) =>
      (e.response?.data is Map && e.response?.data['message'] != null)
          ? e.response!.data['message'] as String
          : 'Network error — please try again';
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.watch(authRepositoryProvider), ref.watch(localStorageProvider)),
);
