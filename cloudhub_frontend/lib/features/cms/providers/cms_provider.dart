import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../models/cms_models.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

final cmsWebsiteFilterProvider = StateProvider<String?>((ref) => null);

final cmsPagesProvider = FutureProvider.autoDispose<List<CmsPage>>((ref) async {
  final client = ref.read(apiClientProvider);
  final websiteId = ref.watch(cmsWebsiteFilterProvider);
  try {
    // Backend /pages returns all pages for the authenticated user.
    // Client-side filter by websiteId (backend ignores ?website_id query param).
    final res = await client.get<List<dynamic>>(ApiEndpoints.pages);
    final all = (res.data ?? [])
        .cast<Map<String, dynamic>>()
        .map(CmsPage.fromJson)
        .toList();
    if (websiteId != null) {
      return all.where((p) => p.websiteId == websiteId).toList();
    }
    return all;
  } on DioException catch (_) {
    final mock = CmsPage.mockList();
    if (websiteId != null) {
      return mock.where((p) => p.websiteId == websiteId).toList();
    }
    return mock;
  }
});

final cmsPageDetailProvider =
    FutureProvider.autoDispose.family<CmsPage, String>((ref, id) async {
  final client = ref.read(apiClientProvider);
  try {
    final res = await client.get<Map<String, dynamic>>(ApiEndpoints.pageById(id));
    return CmsPage.fromJson(res.data!);
  } on DioException catch (_) {
    return CmsPage.mockList().firstWhere((p) => p.id == id,
        orElse: () => CmsPage.mockList().first);
  }
});

final cmsActionsProvider =
    NotifierProvider<CmsActionsNotifier, void>(CmsActionsNotifier.new);

class CmsActionsNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> create({
    required String websiteId,
    required String title,
    required String slug,
    required String content,
    bool published = false,
  }) async {
    final client = ref.read(apiClientProvider);
    await client.post(ApiEndpoints.pages, data: {
      'website_id': websiteId,
      'title': title,
      'slug': slug,
      'content': content,
      'published': published,
    });
    ref.invalidate(cmsPagesProvider);
  }

  Future<void> update(
    String id, {
    String? title,
    String? content,
    bool? published,
  }) async {
    final client = ref.read(apiClientProvider);
    await client.put(ApiEndpoints.pageById(id), data: {
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (published != null) 'published': published,
    });
    ref.invalidate(cmsPagesProvider);
    ref.invalidate(cmsPageDetailProvider(id));
  }

  Future<void> delete(String id) async {
    final client = ref.read(apiClientProvider);
    await client.delete(ApiEndpoints.pageById(id));
    ref.invalidate(cmsPagesProvider);
  }

  Future<void> togglePublish(String id, bool published) async {
    await update(id, published: !published);
  }
}
