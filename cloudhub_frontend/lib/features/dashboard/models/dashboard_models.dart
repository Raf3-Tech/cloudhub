class AnalyticsData {
  final String websiteId;
  final TrafficStats traffic;
  final VisitorStats visitors;
  final UptimeStats uptime;
  final DeviceStats deviceTypes;

  const AnalyticsData({
    required this.websiteId,
    required this.traffic,
    required this.visitors,
    required this.uptime,
    required this.deviceTypes,
  });

  factory AnalyticsData.fromJson(Map<String, dynamic> j) => AnalyticsData(
        websiteId: j['website_id'] as String? ?? '',
        traffic: TrafficStats.fromJson(j['traffic'] as Map<String, dynamic>? ?? {}),
        visitors: VisitorStats.fromJson(j['visitors'] as Map<String, dynamic>? ?? {}),
        uptime: UptimeStats.fromJson(j['uptime'] as Map<String, dynamic>? ?? {}),
        deviceTypes: DeviceStats.fromJson(j['device_types'] as Map<String, dynamic>? ?? {}),
      );

  static AnalyticsData mock() => const AnalyticsData(
        websiteId: 'all',
        traffic: TrafficStats(
          totalRequests: 284650,
          requestsToday: 12340,
          requestsThisWeek: 87200,
          bandwidthGb: 42.8,
        ),
        visitors: VisitorStats(
          uniqueVisitors: 8420,
          returningVisitors: 3180,
          newVisitors: 5240,
          avgSessionDurationSecs: 247,
        ),
        uptime: UptimeStats(
          percentage: 99.7,
          downtimeMinutesThisMonth: 13,
          lastIncident: '2026-05-28T03:12:00Z',
        ),
        deviceTypes: DeviceStats(
          desktopPercent: 58.4,
          mobilePercent: 34.2,
          tabletPercent: 7.4,
        ),
      );
}

class TrafficStats {
  final int totalRequests;
  final int requestsToday;
  final int requestsThisWeek;
  final double bandwidthGb;

  const TrafficStats({
    required this.totalRequests,
    required this.requestsToday,
    required this.requestsThisWeek,
    required this.bandwidthGb,
  });

  factory TrafficStats.fromJson(Map<String, dynamic> j) => TrafficStats(
        totalRequests: (j['total_requests'] as num?)?.toInt() ?? 0,
        requestsToday: (j['requests_today'] as num?)?.toInt() ?? 0,
        requestsThisWeek: (j['requests_this_week'] as num?)?.toInt() ?? 0,
        bandwidthGb: (j['bandwidth_gb'] as num?)?.toDouble() ?? 0,
      );
}

class VisitorStats {
  final int uniqueVisitors;
  final int returningVisitors;
  final int newVisitors;
  final int avgSessionDurationSecs;

  const VisitorStats({
    required this.uniqueVisitors,
    required this.returningVisitors,
    required this.newVisitors,
    required this.avgSessionDurationSecs,
  });

  factory VisitorStats.fromJson(Map<String, dynamic> j) => VisitorStats(
        uniqueVisitors: (j['unique_visitors'] as num?)?.toInt() ?? 0,
        returningVisitors: (j['returning_visitors'] as num?)?.toInt() ?? 0,
        newVisitors: (j['new_visitors'] as num?)?.toInt() ?? 0,
        avgSessionDurationSecs: (j['avg_session_duration_secs'] as num?)?.toInt() ?? 0,
      );
}

class UptimeStats {
  final double percentage;
  final int downtimeMinutesThisMonth;
  final String? lastIncident;

  const UptimeStats({
    required this.percentage,
    required this.downtimeMinutesThisMonth,
    this.lastIncident,
  });

  factory UptimeStats.fromJson(Map<String, dynamic> j) => UptimeStats(
        percentage: (j['percentage'] as num?)?.toDouble() ?? 100,
        downtimeMinutesThisMonth: (j['downtime_minutes_this_month'] as num?)?.toInt() ?? 0,
        lastIncident: j['last_incident'] as String?,
      );
}

class DeviceStats {
  final double desktopPercent;
  final double mobilePercent;
  final double tabletPercent;

  const DeviceStats({
    required this.desktopPercent,
    required this.mobilePercent,
    required this.tabletPercent,
  });

  factory DeviceStats.fromJson(Map<String, dynamic> j) => DeviceStats(
        desktopPercent: (j['desktop_percent'] as num?)?.toDouble() ?? 0,
        mobilePercent: (j['mobile_percent'] as num?)?.toDouble() ?? 0,
        tabletPercent: (j['tablet_percent'] as num?)?.toDouble() ?? 0,
      );
}

// Weekly traffic for chart (mock)
class WeeklyTraffic {
  final String day;
  final int requests;
  final int visitors;

  const WeeklyTraffic({
    required this.day,
    required this.requests,
    required this.visitors,
  });

  static List<WeeklyTraffic> mockData() => const [
        WeeklyTraffic(day: 'Mon', requests: 10200, visitors: 1240),
        WeeklyTraffic(day: 'Tue', requests: 13800, visitors: 1680),
        WeeklyTraffic(day: 'Wed', requests: 11500, visitors: 1420),
        WeeklyTraffic(day: 'Thu', requests: 15200, visitors: 1890),
        WeeklyTraffic(day: 'Fri', requests: 18400, visitors: 2210),
        WeeklyTraffic(day: 'Sat', requests: 9800, visitors: 1120),
        WeeklyTraffic(day: 'Sun', requests: 8050, visitors: 960),
      ];
}
