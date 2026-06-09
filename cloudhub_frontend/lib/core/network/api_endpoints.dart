class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'http://localhost:8080';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String forgotPassword = '/auth/forgot-password';
  static const String profile = '/auth/profile';

  // Websites
  static const String websites = '/websites';
  static String websiteById(String id) => '/websites/$id';

  // Domains
  static const String domains = '/domains';
  static String domainById(String id) => '/domains/$id';

  // Pages (CMS)
  static const String pages = '/pages';
  static String pageById(String id) => '/pages/$id';

  // Tickets
  static const String tickets = '/tickets';
  static String ticketById(String id) => '/tickets/$id';

  // Analytics
  static const String analytics = '/analytics';
  static String analyticsForWebsite(String id) => '/analytics?website_id=$id';

  // Security
  static const String securityReport = '/security-report';
  static String securityReportForWebsite(String id) => '/security-report?website_id=$id';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
}
