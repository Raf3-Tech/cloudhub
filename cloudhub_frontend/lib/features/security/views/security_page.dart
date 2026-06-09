import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../models/security_models.dart';
import '../providers/security_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/mock_data_banner.dart';

class SecurityPage extends ConsumerWidget {
  const SecurityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(securityReportProvider);
    final padding = ResponsiveUtils.pagePadding(context);
    final isDesktop = ResponsiveUtils.isDesktop(context);

    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Security Centre',
                      style: Theme.of(context).textTheme.headlineMedium),
                  Text('Monitor your website security posture',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () => ref.invalidate(securityReportProvider),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Re-scan'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const MockDataBanner(),
          report.when(
            loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary)),
            error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(securityReportProvider)),
            data: (r) => _SecurityContent(report: r, isDesktop: isDesktop),
          ),
        ],
      ),
    );
  }
}

class _SecurityContent extends StatelessWidget {
  const _SecurityContent({required this.report, required this.isDesktop});

  final SecurityReport report;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final overallScore = report.overallScore;

    return Column(
      children: [
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _OverallScoreCard(score: overallScore),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 3,
                child: _VulnerabilityCard(score: report.vulnerabilityScore),
              ),
            ],
          )
        else
          Column(
            children: [
              _OverallScoreCard(score: overallScore),
              const SizedBox(height: 16),
              _VulnerabilityCard(score: report.vulnerabilityScore),
            ],
          ),
        const SizedBox(height: 24),
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _SslCard(ssl: report.sslStatus)),
              const SizedBox(width: 24),
              Expanded(child: _HeadersCard(headers: report.headerAnalysis)),
            ],
          )
        else
          Column(
            children: [
              _SslCard(ssl: report.sslStatus),
              const SizedBox(height: 16),
              _HeadersCard(headers: report.headerAnalysis),
            ],
          ),
        const SizedBox(height: 24),
        _MtlComparisonBanner(),
      ],
    );
  }
}

class _OverallScoreCard extends StatelessWidget {
  const _OverallScoreCard({required this.score});
  final int score;

  Color get _color {
    if (score >= 85) return AppColors.success;
    if (score >= 60) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text('Overall Security Score',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            CircularPercentIndicator(
              radius: 80,
              lineWidth: 12,
              percent: score / 100,
              center: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$score',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: _color,
                    ),
                  ),
                  Text('/100',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppColors.textMuted)),
                ],
              ),
              progressColor: _color,
              backgroundColor: _color.withOpacity(0.1),
              circularStrokeCap: CircularStrokeCap.round,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                score >= 85
                    ? 'Good — Keep it up!'
                    : score >= 60
                        ? 'Fair — Review warnings'
                        : 'Poor — Action required',
                style: TextStyle(
                    color: _color,
                    fontWeight: FontWeight.w600,
                    fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VulnerabilityCard extends StatelessWidget {
  const _VulnerabilityCard({required this.score});
  final VulnerabilityScore score;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vulnerability Scan',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            Row(
              children: [
                _RiskBlock(
                  label: 'Critical',
                  count: score.critical,
                  color: AppColors.error,
                ),
                const SizedBox(width: 16),
                _RiskBlock(
                  label: 'Warnings',
                  count: score.warnings,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 16),
                _RiskBlock(
                  label: 'Grade',
                  value: score.grade,
                  color: AppColors.primary,
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 16),
            if (score.critical > 0) ...[
              const _IssueRow(
                icon: Icons.dangerous_rounded,
                color: AppColors.error,
                label: 'Critical: Outdated server software detected',
                risk: 'Critical',
              ),
              const SizedBox(height: 8),
            ],
            if (score.warnings > 0) ...[
              const _IssueRow(
                icon: Icons.warning_rounded,
                color: AppColors.warning,
                label: 'Warning: Missing Content-Security-Policy on 2 paths',
                risk: 'Medium',
              ),
              const SizedBox(height: 8),
              const _IssueRow(
                icon: Icons.warning_rounded,
                color: AppColors.warning,
                label: 'Warning: Directory listing enabled on /assets',
                risk: 'Low',
              ),
              const SizedBox(height: 8),
              const _IssueRow(
                icon: Icons.info_rounded,
                color: AppColors.info,
                label: 'Info: X-Powered-By header is exposed',
                risk: 'Low',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RiskBlock extends StatelessWidget {
  const _RiskBlock({required this.label, this.count, this.value, required this.color});

  final String label;
  final int? count;
  final String? value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(
              value ?? count.toString(),
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: color),
            ),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _IssueRow extends StatelessWidget {
  const _IssueRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.risk,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String risk;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: Theme.of(context).textTheme.bodyMedium),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(risk,
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _SslCard extends StatelessWidget {
  const _SslCard({required this.ssl});
  final SslStatus ssl;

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
                  ssl.enabled ? Icons.lock_rounded : Icons.lock_open_rounded,
                  color: ssl.enabled ? AppColors.success : AppColors.error,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text('SSL Certificate',
                    style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 20),
            _InfoRow(label: 'Status', value: ssl.enabled ? 'Active' : 'Inactive'),
            _InfoRow(label: 'Grade', value: ssl.grade),
            _InfoRow(label: 'Protocol', value: ssl.protocol),
            if (ssl.expiryDays != null)
              _InfoRow(
                  label: 'Expires in',
                  value: '${ssl.expiryDays} days',
                  valueColor: ssl.expiryDays! < 30
                      ? AppColors.warning
                      : AppColors.success),
          ],
        ),
      ),
    );
  }
}

class _HeadersCard extends StatelessWidget {
  const _HeadersCard({required this.headers});
  final HeaderAnalysis headers;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Security Headers',
                    style: Theme.of(context).textTheme.titleLarge),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Score: ${headers.score}/100',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _HeaderRow(
                label: 'Content-Security-Policy',
                enabled: headers.contentSecurityPolicy),
            _HeaderRow(
                label: 'X-Frame-Options', enabled: headers.xFrameOptions),
            _HeaderRow(
                label: 'X-Content-Type-Options',
                enabled: headers.xContentTypeOptions),
            _HeaderRow(
                label: 'Strict-Transport-Security',
                enabled: headers.strictTransportSecurity),
          ],
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.label, required this.enabled});

  final String label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            enabled ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 18,
            color: enabled ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: Theme.of(context).textTheme.bodyMedium)),
          Text(
            enabled ? 'Present' : 'Missing',
            style: TextStyle(
                color: enabled ? AppColors.success : AppColors.error,
                fontWeight: FontWeight.w600,
                fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// [MTL BUG FLAGGED] - CloudHub addresses: MTL website has no self-service SSL
// management, no security header reporting, and no vulnerability scanning portal.
// CloudHub Security Centre fixes these gaps for customers.
class _MtlComparisonBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryDark.withOpacity(0.05),
            AppColors.primary.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.verified_rounded,
                color: AppColors.success, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CloudHub Security Advantage',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Unlike basic hosting portals, CloudHub provides real-time vulnerability scanning, automated SSL renewal, and security header auditing — all self-service.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
