import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/admin_models.dart';
import '../providers/admin_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../features/websites/providers/website_provider.dart';
import '../../../features/support/providers/ticket_provider.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../shared/widgets/status_badge.dart';

class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(adminDashboardProvider);
    final padding = ResponsiveUtils.pagePadding(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final user = ref.watch(currentUserProvider);

    if (user?.isAdmin != true) {
      return const EmptyState(
        icon: Icons.lock_rounded,
        title: 'Access Denied',
        subtitle: 'You do not have permission to view this page.',
      );
    }

    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Admin Panel',
              style: Theme.of(context).textTheme.headlineMedium),
          Text('Platform overview and management',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          dashboard.when(
            loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary)),
            error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(adminDashboardProvider)),
            data: (d) => Column(
              children: [
                _AdminMetrics(dashboard: d, isDesktop: isDesktop),
                const SizedBox(height: 32),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _RecentWebsites(ref: ref)),
                      const SizedBox(width: 24),
                      Expanded(child: _RecentTickets(ref: ref)),
                    ],
                  )
                else
                  Column(
                    children: [
                      _RecentWebsites(ref: ref),
                      const SizedBox(height: 24),
                      _RecentTickets(ref: ref),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminMetrics extends StatelessWidget {
  const _AdminMetrics({required this.dashboard, required this.isDesktop});

  final AdminDashboard dashboard;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final crossAxis = isDesktop ? 5 : 2;
    final f = NumberFormat.compact();

    return GridView.count(
      crossAxisCount: crossAxis,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: isDesktop ? 1.4 : 1.3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        StatCard(
          title: 'Total Users',
          value: f.format(dashboard.totalUsers),
          icon: Icons.people_rounded,
          color: AppColors.primary,
          trend: '+12 today',
          trendPositive: true,
        ),
        StatCard(
          title: 'Total Websites',
          value: f.format(dashboard.totalWebsites),
          icon: Icons.dns_rounded,
          color: AppColors.primaryDark,
        ),
        StatCard(
          title: 'Active Websites',
          value: f.format(dashboard.activeWebsites),
          icon: Icons.cloud_done_rounded,
          color: AppColors.success,
          trend:
              '${((dashboard.activeWebsites / dashboard.totalWebsites) * 100).toStringAsFixed(0)}% active',
          trendPositive: true,
        ),
        StatCard(
          title: 'Total Domains',
          value: f.format(dashboard.totalDomains),
          icon: Icons.language_rounded,
          color: const Color(0xFF8B5CF6),
        ),
        StatCard(
          title: 'Open Tickets',
          value: dashboard.openTickets.toString(),
          icon: Icons.headset_mic_rounded,
          color: dashboard.openTickets > 10
              ? AppColors.error
              : AppColors.warning,
          trend: dashboard.openTickets > 10 ? 'High volume' : 'Normal',
          trendPositive: dashboard.openTickets <= 10,
        ),
      ],
    );
  }
}

class _RecentWebsites extends StatelessWidget {
  const _RecentWebsites({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final websites = ref.watch(websitesProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Recent Websites',
                    style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                TextButton(
                    onPressed: () => context.go(AppRoutes.websites),
                    child: const Text('View All')),
              ],
            ),
            const SizedBox(height: 16),
            websites.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary, strokeWidth: 2)),
              error: (e, _) => ErrorView(
                  message: 'Failed to load websites',
                  onRetry: () => ref.invalidate(websitesProvider)),
              data: (list) => ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length > 5 ? 5 : list.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final w = list[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.dns_rounded,
                          size: 16, color: AppColors.primary),
                    ),
                    title: Text(w.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text(w.domain,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                    trailing: StatusBadge(status: w.status, small: true),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentTickets extends StatelessWidget {
  const _RecentTickets({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final tickets = ref.watch(ticketsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Recent Tickets',
                    style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                TextButton(
                    onPressed: () => context.go(AppRoutes.support),
                    child: const Text('View All')),
              ],
            ),
            const SizedBox(height: 16),
            tickets.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary, strokeWidth: 2)),
              error: (e, _) => ErrorView(
                  message: 'Failed to load tickets',
                  onRetry: () => ref.invalidate(ticketsProvider)),
              data: (list) => ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length > 5 ? 5 : list.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final t = list[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _priorityColor(t.priority).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(Icons.confirmation_num_outlined,
                          size: 16,
                          color: _priorityColor(t.priority)),
                    ),
                    title: Text(
                      t.subject,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                        DateFormat('d MMM').format(t.createdAt),
                        style: const TextStyle(fontSize: 12)),
                    trailing: StatusBadge(status: t.status, small: true),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _priorityColor(String priority) => switch (priority) {
        'high' => AppColors.error,
        'medium' => AppColors.warning,
        _ => AppColors.success,
      };
}
