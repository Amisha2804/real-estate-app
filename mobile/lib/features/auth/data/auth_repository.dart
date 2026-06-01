import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/local_storage.dart';
import '../domain/user_model.dart';

class AuthRepository {
  AuthRepository(this._dio, this._storage);
  final Dio _dio;
  final LocalStorage _storage;

  /// In mock mode, infer the role from the demo identifier so each of the three
  /// experiences (user / agent / admin) can be explored without a backend.
  UserModel _mockUserFor({String? email, String? phone}) {
    final hint = (email ?? phone ?? '').toLowerCase();
    if (hint.contains('admin')) {
      return const UserModel(
        id: 'mock-admin',
        role: 'ADMIN',
        fullName: 'EstateHub Admin',
        phone: '+911000000001',
        email: 'admin@estatehub.app',
        avatarUrl: 'https://picsum.photos/seed/admin-0/200/200',
        isPhoneVerified: true,
      );
    }
    if (hint.contains('agent')) {
      return const UserModel(
        id: 'agent-1',
        role: 'AGENT',
        fullName: 'Aarav Mehta',
        phone: '+919100000001',
        email: 'agent1@estatehub.app',
        avatarUrl: 'https://picsum.photos/seed/agent-0/200/200',
        isPhoneVerified: true,
      );
    }
    return const UserModel(
      id: 'mock-user',
      role: 'USER',
      fullName: 'Ishaan Gupta',
      phone: '+919200000001',
      email: 'user1@estatehub.app',
      avatarUrl: 'https://picsum.photos/seed/user-0/200/200',
      isPhoneVerified: true,
    );
  }

  Future<UserModel> login({String? email, String? phone, required String password}) async {
    if (AppConfig.useMockData) {
      final user = _mockUserFor(email: email, phone: phone);
      await _storage.saveTokens('mock-access', 'mock-refresh');
      await _storage.saveRole(user.role);
      return user;
    }
    final res = await _dio.post('/auth/login', data: {
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      'password': password,
    });
    return _persist(res.data['data']);
  }

  Future<UserModel> register({
    required String fullName,
    required String phone,
    String? email,
    required String password,
  }) async {
    if (AppConfig.useMockData) {
      await _storage.saveTokens('mock-access', 'mock-refresh');
      await _storage.saveRole('USER');
      return UserModel(id: 'mock', role: 'USER', fullName: fullName, phone: phone, email: email);
    }
    final res = await _dio.post('/auth/register', data: {
      'fullName': fullName,
      'phone': phone,
      if (email != null) 'email': email,
      'password': password,
    });
    return _persist(res.data['data']);
  }

  /// Returns the dev OTP code in mock/dev mode (else null).
  Future<String?> sendOtp(String phone) async {
    if (AppConfig.useMockData) return '123456';
    final res = await _dio.post('/auth/otp/send', data: {'phone': phone});
    return res.data['data']?['devCode'] as String?;
  }

  Future<UserModel> verifyOtp(String phone, String code, {String? fullName}) async {
    if (AppConfig.useMockData) {
      final user = _mockUserFor(phone: phone);
      await _storage.saveTokens('mock-access', 'mock-refresh');
      await _storage.saveRole(user.role);
      return user;
    }
    final res = await _dio.post('/auth/otp/verify', data: {
      'phone': phone,
      'code': code,
      if (fullName != null) 'fullName': fullName,
    });
    return _persist(res.data['data']);
  }

  Future<UserModel> me() async {
    if (AppConfig.useMockData) {
      final role = _storage.role;
      if (role == 'ADMIN') return _mockUserFor(email: 'admin@estatehub.app');
      if (role == 'AGENT') return _mockUserFor(email: 'agent1@estatehub.app');
      return _mockUserFor(email: 'user1@estatehub.app');
    }
    final res = await _dio.get('/auth/me');
    return UserModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    if (!AppConfig.useMockData) {
      try {
        await _dio.post('/auth/logout', data: {'refreshToken': _storage.refreshToken});
      } catch (_) {/* ignore network errors on logout */}
    }
    await _storage.clearTokens();
  }

  UserModel _persist(Map<String, dynamic> data) {
    final tokens = data['tokens'] as Map<String, dynamic>;
    _storage.saveTokens(tokens['accessToken'] as String, tokens['refreshToken'] as String);
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    _storage.saveRole(user.role);
    return user;
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider), ref.watch(localStorageProvider)),
);
