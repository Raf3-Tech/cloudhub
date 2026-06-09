import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/website_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/mock_data_banner.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../shared/widgets/status_badge.dart';

void _showEditWebsiteDialog(
    BuildContext context, WidgetRef ref, dynamic site) {
  final nameCtrl = TextEditingController(text: site.name as String);
  final domainCtrl = TextEditingController(text: site.domain as String);
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Edit Website'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: domainCtrl,
              decoration: const InputDecoration(labelText: 'Domain'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            await ref.read(websiteActionsProvider.notifier).update(
                  site.id as String,
                  name: nameCtrl.text.trim(),
                  domain: domainCtrl.text.trim(),
                );
            if (context.mounted) {
              Navigator.pop(context);
              ref.invalidate(websiteDetailProvider(site.id as String));
            }
          },
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

Future<void> _showEnableSslDialog(
    BuildContext context, WidgetRef ref, String siteId) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Enable Free SSL'),
      content: const Text(
        "This will enable HTTPS for your website using a free Let's Encrypt certificate.\n\nThe change takes effect within 5 minutes.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('Enable SSL'),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    await ref
        .read(websiteActionsProvider.notifier)
        .update(siteId, sslEnabled: true);
    ref.invalidate(websiteDetailProvider(siteId));
  }
}

class WebsiteDetailPage extends ConsumerWidget {
  const WebsiteDetailPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final website = ref.watch(websiteDetailProvider(id));
    final padding = ResponsiveUtils.pagePadding(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return website.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(websiteDetailProvider(id))),
      data: (site) => SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Breadcrumb
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => context.go(AppRoutes.websites),
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: const Text('Websites'),
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.textMuted),
                ),
                const Icon(Icons.chevron_right,
                    size: 16, color: AppColors.textMuted),
                Text(site.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        )),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(site.name,
                          style: Theme.of(context).textTheme.headlineLarge),
                      Row(
                        children: [
                          const Icon(Icons.link,
                              size: 14, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            site.domain,
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(width: 12),
                          StatusBadge(status: site.status),
                        ],
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      _showEditWebsiteDialog(context, ref, site),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const MockDataBanner(),
            const SizedBox(height: 16),
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        _InfoCard(site: site),
                        const SizedBox(height: 24),
                        const _UptimeCard(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        _SslCard(
                            sslEnabled: site.sslEnabled,
                            domain: site.domain,
                            onEnableSsl: () => _showEnableSslDialog(
                                context, ref, site.id)),
                        const SizedBox(height: 24),
                        _HostingPlanCard(
                            onUpgrade: () => context.go(AppRoutes.support)),
                      ],
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  _InfoCard(site: site),
                  const SizedBox(height: 16),
                  _SslCard(
                      sslEnabled: site.sslEnabled,
                      domain: site.domain,
                      onEnableSsl: () =>
                          _showEnableSslDialog(context, ref, site.id)),
                  const SizedBox(height: 16),
                  const _UptimeCard(),
                  const SizedBox(height: 16),
                  _HostingPlanCard(
                      onUpgrade: () => context.go(AppRoutes.support)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.site});
  final dynamic site;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Website Information',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 16),
            MetricRow(label: 'Name', value: site.name),
            MetricRow(label: 'Domain', value: site.domain),
            MetricRow(label: 'Status', value: site.status),
            MetricRow(
              label: 'Created',
              value: DateFormat('d MMM yyyy').format(site.createdAt),
            ),
            MetricRow(
              label: 'Last Updated',
              value: DateFormat('d MMM yyyy').format(site.updatedAt),
            ),
          ],
        ),
      ),
    );
  }
}

class _SslCard extends StatelessWidget {
  const _SslCard(
      {required this.sslEnabled,
      required this.domain,
      this.onEnableSsl});

  final bool sslEnabled;
  final String domain;
  final VoidCallback? onEnableSsl;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  sslEnabled ? Icons.lock_rounded : Icons.lock_open_rounded,
                  color: sslEnabled ? AppColors.success : AppColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text('SSL Status', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (sslEnabled ? AppColors.success : AppColors.warning)
                    .withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: (sslEnabled ? AppColors.success : AppColors.warning)
                      .withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    sslEnabled
                        ? Icons.verified_rounded
                        : Icons.warning_rounded,
                    color: sslEnabled ? AppColors.success : AppColors.warning,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sslEnabled ? 'SSL Active' : 'SSL Not Configured',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: sslEnabled
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        ),
                        Text(
                          sslEnabled
                              ? 'TLS 1.3 · Grade A · Expires in 72 days'
                              : 'Your site is not using HTTPS. Enable SSL to protect your visitors.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!sslEnabled) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onEnableSsl,
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary),
                  child: const Text('Enable Free SSL'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UptimeCard extends ConsumerWidget {
  const _UptimeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uptime = ref.watch(analyticsProvider).maybeWhen(
          data: (a) => a.uptime,
          orElse: () => null,
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Uptime Metrics',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            MetricRow(
              label: '30-day Uptime',
              value: uptime != null
                  ? '${uptime.percentage.toStringAsFixed(2)}%'
                  : '–',
              valueColor: uptime != null && uptime.percentage >= 99.0
                  ? AppColors.success
                  : null,
            ),
            const MetricRow(label: 'Response Time', value: '–'),
            MetricRow(
              label: 'Downtime (this month)',
              value: uptime != null
                  ? '${uptime.downtimeMinutesThisMonth} min'
                  : '–',
            ),
            MetricRow(
              label: 'Last Checked',
              value: uptime != null ? 'Live' : 'N/A',
            ),
          ],
        ),
      ),
    );
  }
}

class _HostingPlanCard extends StatelessWidget {
  const _HostingPlanCard({this.onUpgrade});
  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Hosting Plan',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('Demo',
                      style: TextStyle(
                          color: AppColors.warning,
                          fontSize: 10,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cloud_rounded,
                      color: Colors.white, size: 32),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Business Pro',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16)),
                      Text('Next renewal: 15 Feb 2027',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const MetricRow(label: 'Storage', value: '2.4 GB / 10 GB'),
            const MetricRow(label: 'Bandwidth', value: '42.8 GB / 100 GB'),
            const MetricRow(label: 'Databases', value: '3 / 10'),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onUpgrade,
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 40)),
              child: const Text('Upgrade Plan'),
            ),
          ],
        ),
      ),
    );
  }
}
