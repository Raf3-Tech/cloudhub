import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/dashboard_models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../shared/widgets/mock_data_banner.dart';
import '../../websites/providers/website_provider.dart';
import '../../domains/providers/domain_provider.dart';
import '../../support/providers/ticket_provider.dart';

final analyticsProvider = FutureProvider.autoDispose<AnalyticsData>((ref) async {
  final client = ref.read(apiClientProvider);
  try {
    final res = await client.get<Map<String, dynamic>>(ApiEndpoints.analytics);
    return AnalyticsData.fromJson(res.data!);
  } on DioException catch (_) {
    ref.read(mockDataActiveProvider.notifier).state = true;
    return AnalyticsData.mock();
  }
});

final dashboardSummaryProvider = Provider.autoDispose<DashboardSummary>((ref) {
  final websites = ref.watch(websitesProvider);
  final domains = ref.watch(domainsProvider);
  final tickets = ref.watch(ticketsProvider);

  final activeWebsites = websites.maybeWhen(
    data: (list) => list.where((w) => w.status == 'active').length,
    orElse: () => 0,
  );
  final totalDomains = domains.maybeWhen(
    data: (list) => list.length,
    orElse: () => 0,
  );
  final openTickets = tickets.maybeWhen(
    data: (list) => list.where((t) => t.status == 'open').length,
    orElse: () => 0,
  );

  return DashboardSummary(
    activeWebsites: activeWebsites,
    totalDomains: totalDomains,
    openTickets: openTickets,
  );
});

class DashboardSummary {
  final int activeWebsites;
  final int totalDomains;
  final int openTickets;

  const DashboardSummary({
    required this.activeWebsites,
    required this.totalDomains,
    required this.openTickets,
  });
}
