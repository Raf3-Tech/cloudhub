import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/domain_models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../shared/widgets/mock_data_banner.dart';

final domainsProvider = FutureProvider.autoDispose<List<Domain>>((ref) async {
  final client = ref.read(apiClientProvider);
  try {
    final res = await client.get<List<dynamic>>(ApiEndpoints.domains);
    return (res.data ?? [])
        .cast<Map<String, dynamic>>()
        .map(Domain.fromJson)
        .toList();
  } on DioException catch (_) {
    ref.read(mockDataActiveProvider.notifier).state = true;
    return Domain.mockList();
  }
});

final domainActionsProvider =
    NotifierProvider<DomainActionsNotifier, void>(DomainActionsNotifier.new);

class DomainActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> create({
    required String name,
    required DateTime expirationDate,
    String dnsStatus = 'pending',
  }) async {
    final client = ref.read(apiClientProvider);
    await client.post(ApiEndpoints.domains, data: {
      'name': name,
      'expiration_date': expirationDate.toIso8601String().split('T').first,
      'dns_status': dnsStatus,
    });
    ref.invalidate(domainsProvider);
  }

  Future<void> update(
    String id, {
    DateTime? expirationDate,
    String? dnsStatus,
  }) async {
    final client = ref.read(apiClientProvider);
    await client.put(ApiEndpoints.domainById(id), data: {
      if (expirationDate != null)
        'expiration_date': expirationDate.toIso8601String().split('T').first,
      if (dnsStatus != null) 'dns_status': dnsStatus,
    });
    ref.invalidate(domainsProvider);
  }

  Future<void> delete(String id) async {
    final client = ref.read(apiClientProvider);
    await client.delete(ApiEndpoints.domainById(id));
    ref.invalidate(domainsProvider);
  }
}
