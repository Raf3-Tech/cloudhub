import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/views/login_page.dart';
import '../../features/auth/views/register_page.dart';
import '../../features/auth/views/forgot_password_page.dart';
import '../../features/dashboard/views/dashboard_page.dart';
import '../../features/websites/views/websites_page.dart';
import '../../features/websites/views/website_detail_page.dart';
import '../../features/domains/views/domains_page.dart';
import '../../features/cms/views/cms_pages_list.dart';
import '../../features/cms/views/cms_editor_page.dart';
import '../../features/security/views/security_page.dart';
import '../../features/support/views/tickets_page.dart';
import '../../features/support/views/ticket_detail_page.dart';
import '../../features/admin/views/admin_page.dart';
import '../../shared/layouts/main_layout.dart';

class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const dashboard = '/dashboard';
  static const websites = '/websites';
  static String websiteDetail(String id) => '/websites/$id';
  static const domains = '/domains';
  static const cms = '/cms';
  static const cmsNew = '/cms/new';
  static String cmsEdit(String id) => '/cms/$id/edit';
  static const security = '/security';
  static const support = '/support';
  static String ticketDetail(String id) => '/support/$id';
  static const admin = '/admin';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authListenable = _AuthListenable(ref);

  return GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: authListenable,
    redirect: (context, state) {
      final user = ref.read(currentUserProvider);
      final isOnAuth = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.forgotPassword;

      if (user == null && !isOnAuth) return AppRoutes.login;
      if (user != null && isOnAuth) return AppRoutes.dashboard;

      if (state.matchedLocation == AppRoutes.admin &&
          user?.isAdmin != true) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainLayout(
          title: _titleFor(state.matchedLocation),
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, __) => const DashboardPage(),
          ),
          GoRoute(
            path: AppRoutes.websites,
            builder: (_, __) => const WebsitesPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    WebsiteDetailPage(id: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.domains,
            builder: (_, __) => const DomainsPage(),
          ),
          GoRoute(
            path: AppRoutes.cms,
            builder: (_, __) => const CmsPagesListPage(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (_, __) => const CmsEditorPage(),
              ),
              GoRoute(
                path: ':id/edit',
                builder: (_, state) =>
                    CmsEditorPage(pageId: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.security,
            builder: (_, __) => const SecurityPage(),
          ),
          GoRoute(
            path: AppRoutes.support,
            builder: (_, __) => const TicketsPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) =>
                    TicketDetailPage(ticketId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.admin,
            builder: (_, __) => const AdminPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/',
        redirect: (_, __) => AppRoutes.login,
      ),
    ],
  );
});

String _titleFor(String location) {
  if (location.startsWith('/dashboard')) return 'Dashboard';
  if (location.startsWith('/websites')) return 'Website Management';
  if (location.startsWith('/domains')) return 'Domain Management';
  if (location.startsWith('/cms')) return 'CMS Builder';
  if (location.startsWith('/security')) return 'Security Centre';
  if (location.startsWith('/support')) return 'Support';
  if (location.startsWith('/admin')) return 'Admin Panel';
  return 'CloudHub';
}

class _AuthListenable extends ChangeNotifier {
  _AuthListenable(this._ref) {
    _ref.listen(currentUserProvider, (_, __) => notifyListeners());
  }
  final Ref _ref;
}
