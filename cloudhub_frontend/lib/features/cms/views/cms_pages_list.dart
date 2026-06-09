import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/cms_models.dart';
import '../providers/cms_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_badge.dart';

class CmsPagesListPage extends ConsumerWidget {
  const CmsPagesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pages = ref.watch(cmsPagesProvider);
    final padding = ResponsiveUtils.pagePadding(context);

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CMS Builder',
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text('Create and manage your website pages',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.cmsNew),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Page'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: pages.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
              error: (e, _) => ErrorView(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(cmsPagesProvider)),
              data: (list) {
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.article_outlined,
                    title: 'No pages yet',
                    subtitle: 'Create your first page to start building content.',
                    action: () => context.go(AppRoutes.cmsNew),
                    actionLabel: 'Create Page',
                  );
                }
                return _PagesTable(pages: list, ref: ref);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PagesTable extends StatelessWidget {
  const _PagesTable({required this.pages, required this.ref});
  final List<CmsPage> pages;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.surfaceVariant),
          columnSpacing: 24,
          columns: const [
            DataColumn(label: Text('Title')),
            DataColumn(label: Text('Slug')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Last Updated')),
            DataColumn(label: Text('Actions')),
          ],
          rows: pages
              .map((p) => DataRow(
                    cells: [
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primaryDark.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(Icons.article_rounded,
                                  size: 14, color: AppColors.primaryDark),
                            ),
                            const SizedBox(width: 10),
                            Text(p.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      DataCell(
                        Text('/${p.slug}',
                            style: const TextStyle(
                                color: AppColors.textMuted,
                                fontFamily: 'monospace',
                                fontSize: 13)),
                      ),
                      DataCell(StatusBadge(
                          status: p.published ? 'active' : 'inactive')),
                      DataCell(Text(
                          DateFormat('d MMM yyyy').format(p.updatedAt))),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () =>
                                context.go(AppRoutes.cmsEdit(p.id)),
                            tooltip: 'Edit',
                            color: AppColors.primary,
                          ),
                          IconButton(
                            icon: Icon(
                              p.published
                                  ? Icons.unpublished_outlined
                                  : Icons.publish_rounded,
                              size: 18,
                            ),
                            onPressed: () => ref
                                .read(cmsActionsProvider.notifier)
                                .togglePublish(p.id, p.published),
                            tooltip: p.published ? 'Unpublish' : 'Publish',
                            color: p.published
                                ? AppColors.warning
                                : AppColors.success,
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outlined, size: 18),
                            onPressed: () =>
                                _confirmDelete(context, ref, p),
                            tooltip: 'Delete',
                            color: AppColors.error,
                          ),
                        ],
                      )),
                    ],
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, CmsPage page) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Page'),
        content: Text('Delete "${page.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(cmsActionsProvider.notifier).delete(page.id);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
