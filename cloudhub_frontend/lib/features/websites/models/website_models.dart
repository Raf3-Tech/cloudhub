class Website {
  final String id;
  final String userId;
  final String name;
  final String domain;
  final String status;
  final bool sslEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Website({
    required this.id,
    required this.userId,
    required this.name,
    required this.domain,
    required this.status,
    required this.sslEnabled,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Website.fromJson(Map<String, dynamic> j) => Website(
        id: j['id'] as String,
        userId: j['user_id'] as String,
        name: j['name'] as String,
        domain: j['domain'] as String,
        status: j['status'] as String? ?? 'inactive',
        sslEnabled: j['ssl_enabled'] as bool? ?? false,
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );

  static List<Website> mockList() => [
        Website(
          id: 'web-001',
          userId: 'usr-001',
          name: 'Main Business Site',
          domain: 'example.co.mw',
          status: 'active',
          sslEnabled: true,
          createdAt: DateTime(2024, 3, 1),
          updatedAt: DateTime(2026, 6, 1),
        ),
        Website(
          id: 'web-002',
          userId: 'usr-001',
          name: 'E-Commerce Store',
          domain: 'shop.example.co.mw',
          status: 'active',
          sslEnabled: true,
          createdAt: DateTime(2024, 5, 12),
          updatedAt: DateTime(2026, 5, 28),
        ),
        Website(
          id: 'web-003',
          userId: 'usr-001',
          name: 'Blog',
          domain: 'blog.example.co.mw',
          status: 'inactive',
          sslEnabled: false,
          createdAt: DateTime(2025, 1, 8),
          updatedAt: DateTime(2025, 12, 15),
        ),
        Website(
          id: 'web-004',
          userId: 'usr-001',
          name: 'Staging Environment',
          domain: 'staging.example.co.mw',
          status: 'suspended',
          sslEnabled: false,
          createdAt: DateTime(2025, 6, 20),
          updatedAt: DateTime(2026, 1, 10),
        ),
      ];
}
