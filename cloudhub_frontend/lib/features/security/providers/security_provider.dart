import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/security_models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../shared/widgets/mock_data_banner.dart';

final securityWebsiteProvider = StateProvider<String?>((ref) => null);

final securityReportProvider =
    FutureProvider.autoDispose<SecurityReport>((ref) async {
  final client = ref.read(apiClientProvider);
  final websiteId = ref.watch(securityWebsiteProvider);
  try {
    final path = websiteId != null
        ? ApiEndpoints.securityReportForWebsite(websiteId)
        : ApiEndpoints.securityReport;
    final res = await client.get<Map<String, dynamic>>(path);
    return SecurityReport.fromJson(res.data!);
  } on DioException catch (_) {
    ref.read(mockDataActiveProvider.notifier).state = true;
    return SecurityReport.mock();
  }
});
