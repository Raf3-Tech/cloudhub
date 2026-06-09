import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/auth_models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

// Current authenticated user
final currentUserProvider = StateProvider<UserProfile?>((ref) => null);

// Auth notifier
final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, void>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<AuthResponse> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );
      final auth = AuthResponse.fromJson(res.data!);
      await ApiClient.saveToken(auth.token);
      ref.read(currentUserProvider.notifier).state = auth.user;
      state = const AsyncData(null);
      return auth;
    } on DioException catch (e) {
      final ex = ApiException.fromDio(e);
      state = AsyncError(ex, StackTrace.current);
      throw ex;
    }
  }

  Future<AuthResponse> register(
      String email, String password, String fullName) async {
    state = const AsyncLoading();
    try {
      final client = ref.read(apiClientProvider);
      final res = await client.post<Map<String, dynamic>>(
        ApiEndpoints.register,
        data: {'email': email, 'password': password, 'full_name': fullName},
      );
      final auth = AuthResponse.fromJson(res.data!);
      await ApiClient.saveToken(auth.token);
      ref.read(currentUserProvider.notifier).state = auth.user;
      state = const AsyncData(null);
      return auth;
    } on DioException catch (e) {
      final ex = ApiException.fromDio(e);
      state = AsyncError(ex, StackTrace.current);
      throw ex;
    }
  }

  Future<void> forgotPassword(String email) async {
    state = const AsyncLoading();
    try {
      final client = ref.read(apiClientProvider);
      await client.post(
        ApiEndpoints.forgotPassword,
        data: {'email': email},
      );
      state = const AsyncData(null);
    } on DioException catch (e) {
      final ex = ApiException.fromDio(e);
      state = AsyncError(ex, StackTrace.current);
      throw ex;
    }
  }

  Future<void> loadProfile() async {
    try {
      final token = await ApiClient.getToken();
      if (token == null) return;
      final client = ref.read(apiClientProvider);
      final res = await client.get<Map<String, dynamic>>(ApiEndpoints.profile);
      final user = UserProfile.fromJson(res.data!);
      ref.read(currentUserProvider.notifier).state = user;
    } on DioException catch (_) {
      await signOut();
    }
  }

  Future<void> signOut() async {
    await ApiClient.clearToken();
    ref.read(currentUserProvider.notifier).state = null;
    state = const AsyncData(null);
  }
}

// Mock data fallback for development
class MockAuthService {
  static final mockUser = UserProfile(
    id: 'usr-001',
    email: 'demo@cloudhub.mw',
    fullName: 'Demo User',
    role: 'customer',
    isActive: true,
    createdAt: DateTime(2024, 1, 15),
  );

  static final mockAdmin = UserProfile(
    id: 'usr-admin-001',
    email: 'admin@cloudhub.mw',
    fullName: 'Admin User',
    role: 'admin',
    isActive: true,
    createdAt: DateTime(2024, 1, 1),
  );
}
