class AdminDashboard {
  final int totalUsers;
  final int totalWebsites;
  final int totalDomains;
  final int openTickets;
  final int activeWebsites;

  const AdminDashboard({
    required this.totalUsers,
    required this.totalWebsites,
    required this.totalDomains,
    required this.openTickets,
    required this.activeWebsites,
  });

  factory AdminDashboard.fromJson(Map<String, dynamic> j) => AdminDashboard(
        totalUsers: (j['total_users'] as num?)?.toInt() ?? 0,
        totalWebsites: (j['total_websites'] as num?)?.toInt() ?? 0,
        totalDomains: (j['total_domains'] as num?)?.toInt() ?? 0,
        openTickets: (j['open_tickets'] as num?)?.toInt() ?? 0,
        activeWebsites: (j['active_websites'] as num?)?.toInt() ?? 0,
      );

  static AdminDashboard mock() => const AdminDashboard(
        totalUsers: 1428,
        totalWebsites: 3274,
        totalDomains: 2891,
        openTickets: 47,
        activeWebsites: 2956,
      );
}
