import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models/dashboard_models.dart';
import '../providers/dashboard_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/security/providers/security_provider.dart';
import '../../../shared/widgets/mock_data_banner.dart';
import '../../../shared/widgets/stat_card.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);
    final summary = ref.watch(dashboardSummaryProvider);
    final user = ref.watch(currentUserProvider);
    final securityScore = ref.watch(securityReportProvider).maybeWhen(
      data: (r) => r.overallScore,
      orElse: () => 85,
    );
    final padding = ResponsiveUtils.pagePadding(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GreetingHeader(userName: user?.fullName.split(' ').first ?? 'there'),
          const SizedBox(height: 16),
          const MockDataBanner(),
          const SizedBox(height: 8),
          // Stat cards
          analytics.when(
            loading: () => _StatsShimmer(),
            error: (_, __) => _StatCards(
              summary: summary,
              analytics: AnalyticsData.mock(),
              securityScore: securityScore,
            ),
            data: (data) => _StatCards(
                summary: summary,
                analytics: data,
                securityScore: securityScore),
          ),
          const SizedBox(height: 32),
          // Charts row
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: analytics.when(
                    loading: () => _ChartCard(
                        title: 'Traffic Overview', child: _LoadingChart()),
                    error: (_, __) => _TrafficChart(
                        data: WeeklyTraffic.mockData()),
                    data: (_) =>
                        _TrafficChart(data: WeeklyTraffic.mockData()),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: analytics.when(
                    loading: () =>
                        _ChartCard(title: 'Device Split', child: _LoadingChart()),
                    error: (_, __) =>
                        _DeviceChart(stats: AnalyticsData.mock().deviceTypes),
                    data: (data) => _DeviceChart(stats: data.deviceTypes),
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                analytics.when(
                  loading: () =>
                      _ChartCard(title: 'Traffic Overview', child: _LoadingChart()),
                  error: (_, __) =>
                      _TrafficChart(data: WeeklyTraffic.mockData()),
                  data: (_) => _TrafficChart(data: WeeklyTraffic.mockData()),
                ),
                const SizedBox(height: 24),
                analytics.when(
                  loading: () =>
                      _ChartCard(title: 'Device Split', child: _LoadingChart()),
                  error: (_, __) =>
                      _DeviceChart(stats: AnalyticsData.mock().deviceTypes),
                  data: (data) => _DeviceChart(stats: data.deviceTypes),
                ),
              ],
            ),
          const SizedBox(height: 32),
          // Uptime row
          analytics.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) =>
                _UptimeCard(stats: AnalyticsData.mock().uptime),
            data: (data) => _UptimeCard(stats: data.uptime),
          ),
        ],
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.userName});
  final String userName;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_greeting, $userName',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text(
                DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'website':
                context.go(AppRoutes.websites);
              case 'domain':
                context.go(AppRoutes.domains);
              case 'ticket':
                context.go(AppRoutes.support);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'website',
              child: ListTile(
                leading: Icon(Icons.dns_rounded),
                title: Text('New Website'),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            ),
            PopupMenuItem(
              value: 'domain',
              child: ListTile(
                leading: Icon(Icons.language_rounded),
                title: Text('Register Domain'),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            ),
            PopupMenuItem(
              value: 'ticket',
              child: ListTile(
                leading: Icon(Icons.headset_mic_rounded),
                title: Text('New Support Ticket'),
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            ),
          ],
          child: FilledButton.icon(
            onPressed: null,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Quick Action'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.primary,
              disabledForegroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCards extends StatelessWidget {
  const _StatCards(
      {required this.summary,
      required this.analytics,
      required this.securityScore});

  final DashboardSummary summary;
  final AnalyticsData analytics;
  final int securityScore;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final isMobile = ResponsiveUtils.isMobile(context);
    final crossAxis = isDesktop ? 5 : (isMobile ? 2 : 3);

    return GridView.count(
      crossAxisCount: crossAxis,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: isDesktop ? 1.4 : 1.3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        StatCard(
          title: 'Active Websites',
          value: summary.activeWebsites.toString(),
          icon: Icons.dns_rounded,
          color: AppColors.primary,
          trend: '+2 this month',
          trendPositive: true,
        ),
        StatCard(
          title: 'Hosting Status',
          value: '${analytics.uptime.percentage.toStringAsFixed(1)}%',
          icon: Icons.cloud_done_rounded,
          color: AppColors.success,
          subtitle: 'Uptime this month',
          trend: 'Online',
          trendPositive: true,
        ),
        StatCard(
          title: 'Total Domains',
          value: summary.totalDomains.toString(),
          icon: Icons.language_rounded,
          color: AppColors.primaryDark,
        ),
        StatCard(
          title: 'Open Tickets',
          value: summary.openTickets.toString(),
          icon: Icons.headset_mic_rounded,
          color: summary.openTickets > 0
              ? AppColors.warning
              : AppColors.success,
          trend: summary.openTickets > 0 ? 'Needs attention' : 'All clear',
          trendPositive: summary.openTickets == 0,
        ),
        StatCard(
          title: 'Security Score',
          value: '$securityScore/100',
          icon: Icons.security_rounded,
          color: securityScore >= 80 ? AppColors.success : AppColors.warning,
          subtitle: securityScore >= 90
              ? 'Grade A'
              : securityScore >= 80
                  ? 'Grade B+'
                  : 'Grade C',
          trend: securityScore >= 80 ? 'Good standing' : 'Review needed',
          trendPositive: securityScore >= 80,
        ),
      ],
    );
  }
}

class _TrafficChart extends StatelessWidget {
  const _TrafficChart({required this.data});
  final List<WeeklyTraffic> data;

  @override
  Widget build(BuildContext context) {
    // Mock: no /analytics/weekly endpoint yet; replace when backend implements it.
    return _ChartCard(
      title: 'Traffic Overview',
      subtitle: 'Last 7 days · Requests per day  ·  Demo data',
      child: SizedBox(
        height: 220,
        child: BarChart(
          BarChartData(
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                  '${data[group.x].day}\n${NumberFormat.compact().format(rod.toY.toInt())} req',
                  const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12),
                ),
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 48,
                  getTitlesWidget: (value, _) => Text(
                    NumberFormat.compact().format(value),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textMuted),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, _) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      data[value.toInt()].day,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted),
                    ),
                  ),
                ),
              ),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => const FlLine(
                color: AppColors.border,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(
              data.length,
              (i) => BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: data[i].requests.toDouble(),
                    width: 28,
                    color: AppColors.primary,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4)),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: 20000,
                      color: AppColors.backgroundLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeviceChart extends StatelessWidget {
  const _DeviceChart({required this.stats});
  final DeviceStats stats;

  @override
  Widget build(BuildContext context) {
    return _ChartCard(
      title: 'Device Split',
      child: SizedBox(
        height: 220,
        child: Row(
          children: [
            Expanded(
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 48,
                  sections: [
                    PieChartSectionData(
                      value: stats.desktopPercent,
                      color: AppColors.primary,
                      title: '',
                      radius: 48,
                    ),
                    PieChartSectionData(
                      value: stats.mobilePercent,
                      color: AppColors.primaryDark,
                      title: '',
                      radius: 48,
                    ),
                    PieChartSectionData(
                      value: stats.tabletPercent,
                      color: AppColors.accent.withOpacity(0.8),
                      title: '',
                      radius: 48,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Legend(
                    color: AppColors.primary,
                    label: 'Desktop',
                    value: '${stats.desktopPercent.toStringAsFixed(1)}%'),
                const SizedBox(height: 12),
                _Legend(
                    color: AppColors.primaryDark,
                    label: 'Mobile',
                    value: '${stats.mobilePercent.toStringAsFixed(1)}%'),
                const SizedBox(height: 12),
                _Legend(
                    color: AppColors.warning,
                    label: 'Tablet',
                    value: '${stats.tabletPercent.toStringAsFixed(1)}%'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(
      {required this.color, required this.label, required this.value});

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration:
              BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textMuted)),
            Text(value,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
          ],
        ),
      ],
    );
  }
}

class _UptimeCard extends StatelessWidget {
  const _UptimeCard({required this.stats});
  final UptimeStats stats;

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
                const Icon(Icons.monitor_heart_rounded,
                    color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text('Uptime Monitor',
                    style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '● All Systems Operational',
                    style: TextStyle(
                        color: AppColors.success,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: MetricRow(
                    label: 'Uptime %',
                    value: '${stats.percentage.toStringAsFixed(2)}%',
                    valueColor: AppColors.success,
                  ),
                ),
                Expanded(
                  child: MetricRow(
                    label: 'Downtime (min)',
                    value: stats.downtimeMinutesThisMonth.toString(),
                  ),
                ),
                if (stats.lastIncident != null)
                  Expanded(
                    child: MetricRow(
                      label: 'Last Incident',
                      value: DateFormat('d MMM').format(
                          DateTime.parse(stats.lastIncident!)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            // Uptime bars (visual representation)
            _UptimeBars(percentage: stats.percentage),
          ],
        ),
      ),
    );
  }
}

class _UptimeBars extends StatelessWidget {
  const _UptimeBars({required this.percentage});
  final double percentage;

  @override
  Widget build(BuildContext context) {
    const bars = 30;
    final downBars = ((100 - percentage) / 100 * bars).round();

    return Wrap(
      spacing: 3,
      runSpacing: 3,
      children: List.generate(bars, (i) {
        final isDown = i >= bars - downBars;
        return Container(
          width: 20,
          height: 28,
          decoration: BoxDecoration(
            color: isDown
                ? AppColors.error.withOpacity(0.4)
                : AppColors.success.withOpacity(0.6),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child, this.subtitle});

  final String title;
  final Widget child;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}

class _StatsShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final crossAxis = isDesktop ? 5 : 2;
    return GridView.count(
      crossAxisCount: crossAxis,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: List.generate(
        5,
        (_) => Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                    )),
                const Spacer(),
                Container(
                  width: 80,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 120,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 220,
      child: Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 2,
        ),
      ),
    );
  }
}
