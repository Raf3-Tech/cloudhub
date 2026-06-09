import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/website_models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../shared/widgets/mock_data_banner.dart';

final websitesProvider = FutureProvider.autoDispose<List<Website>>((ref) async {
  final client = ref.read(apiClientProvider);
  try {
    final res = await client.get<List<dynamic>>(ApiEndpoints.websites);
    return (res.data ?? [])
        .cast<Map<String, dynamic>>()
        .map(Website.fromJson)
        .toList();
  } on DioException catch (_) {
    ref.read(mockDataActiveProvider.notifier).state = true;
    return Website.mockList();
  }
});

final selectedWebsiteProvider = StateProvider<Website?>((ref) => null);

final websiteDetailProvider =
    FutureProvider.autoDispose.family<Website, String>((ref, id) async {
  final client = ref.read(apiClientProvider);
  try {
    final res =
        await client.get<Map<String, dynamic>>(ApiEndpoints.websiteById(id));
    return Website.fromJson(res.data!);
  } on DioException catch (_) {
    return Website.mockList().firstWhere((w) => w.id == id,
        orElse: () => Website.mockList().first);
  }
});

final websiteActionsProvider =
    NotifierProvider<WebsiteActionsNotifier, void>(WebsiteActionsNotifier.new);

class WebsiteActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> create({
    required String name,
    required String domain,
    required bool sslEnabled,
  }) async {
    final client = ref.read(apiClientProvider);
    await client.post(
      ApiEndpoints.websites,
      data: {'name': name, 'domain': domain, 'ssl_enabled': sslEnabled},
    );
    ref.invalidate(websitesProvider);
  }

  Future<void> update(
    String id, {
    String? name,
    String? domain,
    String? status,
    bool? sslEnabled,
  }) async {
    final client = ref.read(apiClientProvider);
    await client.put(
      ApiEndpoints.websiteById(id),
      data: {
        if (name != null) 'name': name,
        if (domain != null) 'domain': domain,
        if (status != null) 'status': status,
        if (sslEnabled != null) 'ssl_enabled': sslEnabled,
      },
    );
    ref.invalidate(websitesProvider);
  }

  Future<void> delete(String id) async {
    final client = ref.read(apiClientProvider);
    await client.delete(ApiEndpoints.websiteById(id));
    ref.invalidate(websitesProvider);
  }
}
