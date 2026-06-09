class Domain {
  final String id;
  final String userId;
  final String name;
  final DateTime expirationDate;
  final String dnsStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Domain({
    required this.id,
    required this.userId,
    required this.name,
    required this.expirationDate,
    required this.dnsStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isExpiringSoon =>
      expirationDate.difference(DateTime.now()).inDays < 30;
  bool get isExpired => expirationDate.isBefore(DateTime.now());

  factory Domain.fromJson(Map<String, dynamic> j) => Domain(
        id: j['id'] as String,
        userId: j['user_id'] as String,
        name: j['name'] as String,
        expirationDate: DateTime.parse(j['expiration_date'] as String),
        dnsStatus: j['dns_status'] as String? ?? 'unknown',
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );

  static List<Domain> mockList() => [
        Domain(
          id: 'dom-001',
          userId: 'usr-001',
          name: 'example.co.mw',
          expirationDate: DateTime(2027, 3, 15),
          dnsStatus: 'active',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2026, 3, 1),
        ),
        Domain(
          id: 'dom-002',
          userId: 'usr-001',
          name: 'mystore.mw',
          expirationDate: DateTime(2026, 7, 5),
          dnsStatus: 'active',
          createdAt: DateTime(2023, 7, 5),
          updatedAt: DateTime(2025, 7, 5),
        ),
        Domain(
          id: 'dom-003',
          userId: 'usr-001',
          name: 'myblog.mw',
          expirationDate: DateTime(2026, 6, 20),
          dnsStatus: 'pending',
          createdAt: DateTime(2023, 6, 20),
          updatedAt: DateTime(2026, 6, 1),
        ),
      ];
}
