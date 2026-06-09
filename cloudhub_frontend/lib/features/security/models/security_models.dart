class SecurityReport {
  final String websiteId;
  final SslStatus sslStatus;
  final HeaderAnalysis headerAnalysis;
  final VulnerabilityScore vulnerabilityScore;

  const SecurityReport({
    required this.websiteId,
    required this.sslStatus,
    required this.headerAnalysis,
    required this.vulnerabilityScore,
  });

  factory SecurityReport.fromJson(Map<String, dynamic> j) => SecurityReport(
        websiteId: j['website_id'] as String? ?? '',
        sslStatus: SslStatus.fromJson(j['ssl_status'] as Map<String, dynamic>? ?? {}),
        headerAnalysis:
            HeaderAnalysis.fromJson(j['header_analysis'] as Map<String, dynamic>? ?? {}),
        vulnerabilityScore: VulnerabilityScore.fromJson(
            j['vulnerability_score'] as Map<String, dynamic>? ?? {}),
      );

  static SecurityReport mock() => const SecurityReport(
        websiteId: 'web-001',
        sslStatus: SslStatus(
          enabled: true,
          grade: 'A',
          expiryDays: 72,
          protocol: 'TLSv1.3',
        ),
        headerAnalysis: HeaderAnalysis(
          contentSecurityPolicy: true,
          xFrameOptions: true,
          xContentTypeOptions: true,
          strictTransportSecurity: true,
          score: 92,
        ),
        vulnerabilityScore: VulnerabilityScore(
          score: 85,
          grade: 'B+',
          issuesFound: 3,
          critical: 0,
          warnings: 3,
        ),
      );

  int get overallScore =>
      ((sslStatus.enabled ? 100 : 0) + headerAnalysis.score + vulnerabilityScore.score) ~/ 3;
}

class SslStatus {
  final bool enabled;
  final String grade;
  final int? expiryDays;
  final String protocol;

  const SslStatus({
    required this.enabled,
    required this.grade,
    this.expiryDays,
    required this.protocol,
  });

  factory SslStatus.fromJson(Map<String, dynamic> j) => SslStatus(
        enabled: j['enabled'] as bool? ?? false,
        grade: j['grade'] as String? ?? 'F',
        expiryDays: (j['expiry_days'] as num?)?.toInt(),
        protocol: j['protocol'] as String? ?? 'Unknown',
      );
}

class HeaderAnalysis {
  final bool contentSecurityPolicy;
  final bool xFrameOptions;
  final bool xContentTypeOptions;
  final bool strictTransportSecurity;
  final int score;

  const HeaderAnalysis({
    required this.contentSecurityPolicy,
    required this.xFrameOptions,
    required this.xContentTypeOptions,
    required this.strictTransportSecurity,
    required this.score,
  });

  factory HeaderAnalysis.fromJson(Map<String, dynamic> j) => HeaderAnalysis(
        contentSecurityPolicy: j['content_security_policy'] as bool? ?? false,
        xFrameOptions: j['x_frame_options'] as bool? ?? false,
        xContentTypeOptions: j['x_content_type_options'] as bool? ?? false,
        strictTransportSecurity: j['strict_transport_security'] as bool? ?? false,
        score: (j['score'] as num?)?.toInt() ?? 0,
      );
}

class VulnerabilityScore {
  final int score;
  final String grade;
  final int issuesFound;
  final int critical;
  final int warnings;

  const VulnerabilityScore({
    required this.score,
    required this.grade,
    required this.issuesFound,
    required this.critical,
    required this.warnings,
  });

  factory VulnerabilityScore.fromJson(Map<String, dynamic> j) => VulnerabilityScore(
        score: (j['score'] as num?)?.toInt() ?? 0,
        grade: j['grade'] as String? ?? 'F',
        issuesFound: (j['issues_found'] as num?)?.toInt() ?? 0,
        critical: (j['critical'] as num?)?.toInt() ?? 0,
        warnings: (j['warnings'] as num?)?.toInt() ?? 0,
      );
}
