class CmsPage {
  final String id;
  final String websiteId;
  final String title;
  final String slug;
  final String content;
  final bool published;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CmsPage({
    required this.id,
    required this.websiteId,
    required this.title,
    required this.slug,
    required this.content,
    required this.published,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CmsPage.fromJson(Map<String, dynamic> j) => CmsPage(
        id: j['id'] as String,
        websiteId: j['website_id'] as String,
        title: j['title'] as String,
        slug: j['slug'] as String,
        content: j['content'] as String? ?? '',
        published: j['published'] as bool? ?? false,
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.parse(j['updated_at'] as String),
      );

  CmsPage copyWith({
    String? title,
    String? slug,
    String? content,
    bool? published,
  }) =>
      CmsPage(
        id: id,
        websiteId: websiteId,
        title: title ?? this.title,
        slug: slug ?? this.slug,
        content: content ?? this.content,
        published: published ?? this.published,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );

  static List<CmsPage> mockList() => [
        CmsPage(
          id: 'pg-001',
          websiteId: 'web-001',
          title: 'Home',
          slug: 'home',
          content:
              '<h1>Welcome to Our Business</h1><p>We provide world-class services across Malawi.</p>',
          published: true,
          createdAt: DateTime(2024, 3, 5),
          updatedAt: DateTime(2026, 5, 20),
        ),
        CmsPage(
          id: 'pg-002',
          websiteId: 'web-001',
          title: 'About Us',
          slug: 'about',
          content: '<h1>About Us</h1><p>Founded in 2018, we are a leading provider of digital services.</p>',
          published: true,
          createdAt: DateTime(2024, 3, 10),
          updatedAt: DateTime(2026, 4, 12),
        ),
        CmsPage(
          id: 'pg-003',
          websiteId: 'web-001',
          title: 'Contact',
          slug: 'contact',
          content: '<h1>Contact Us</h1><p>Get in touch with our team.</p>',
          published: false,
          createdAt: DateTime(2024, 4, 1),
          updatedAt: DateTime(2026, 3, 8),
        ),
        CmsPage(
          id: 'pg-004',
          websiteId: 'web-001',
          title: 'Services',
          slug: 'services',
          content: '<h1>Our Services</h1><p>We offer hosting, domains, and digital transformation services.</p>',
          published: true,
          createdAt: DateTime(2024, 4, 15),
          updatedAt: DateTime(2026, 6, 1),
        ),
      ];
}
