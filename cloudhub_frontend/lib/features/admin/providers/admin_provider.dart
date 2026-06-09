import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/admin_models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

final adminDashboardProvider =
    FutureProvider.autoDispose<AdminDashboard>((ref) async {
  final client = ref.read(apiClientProvider);
  try {
    final res =
        await client.get<Map<String, dynamic>>(ApiEndpoints.adminDashboard);
    return AdminDashboard.fromJson(res.data!);
  } on DioException catch (_) {
    return AdminDashboard.mock();
  }
});
