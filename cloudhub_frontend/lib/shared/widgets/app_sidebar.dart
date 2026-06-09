import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../features/auth/providers/auth_provider.dart';

class AppSidebar extends ConsumerWidget {
  const AppSidebar({super.key, this.onNavTap});
  final VoidCallback? onNavTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final user = ref.watch(currentUserProvider);

    return Container(
      width: 256,
      color: AppColors.sidebarBg,
      child: Column(
        children: [
          _SidebarHeader(),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              children: [
                _NavItem(
                  icon: Icons.dashboard_rounded,
                  label: AppStrings.dashboard,
                  route: AppRoutes.dashboard,
                  currentLocation: location,
                  onTap: onNavTap,
                ),
                _NavItem(
                  icon: Icons.dns_rounded,
                  label: AppStrings.websites,
                  route: AppRoutes.websites,
                  currentLocation: location,
                  onTap: onNavTap,
                ),
                _NavItem(
                  icon: Icons.language_rounded,
                  label: AppStrings.domains,
                  route: AppRoutes.domains,
                  currentLocation: location,
                  onTap: onNavTap,
                ),
                _NavItem(
                  icon: Icons.article_rounded,
                  label: AppStrings.cms,
                  route: AppRoutes.cms,
                  currentLocation: location,
                  onTap: onNavTap,
                ),
                _NavItem(
                  icon: Icons.security_rounded,
                  label: AppStrings.security,
                  route: AppRoutes.security,
                  currentLocation: location,
                  onTap: onNavTap,
                ),
                _NavItem(
                  icon: Icons.headset_mic_rounded,
                  label: AppStrings.support,
                  route: AppRoutes.support,
                  currentLocation: location,
                  onTap: onNavTap,
                ),
                if (user?.isAdmin == true) ...[
                  const _SectionDivider(label: 'Administration'),
                  _NavItem(
                    icon: Icons.admin_panel_settings_rounded,
                    label: AppStrings.admin,
                    route: AppRoutes.admin,
                    currentLocation: location,
                    onTap: onNavTap,
                  ),
                ],
              ],
            ),
          ),
          _SidebarFooter(user: user, ref: ref),
        ],
      ),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF1E2A44), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.cloud_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Text(
            AppStrings.appName,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.currentLocation,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String route;
  final String currentLocation;
  final VoidCallback? onTap;

  bool get _isActive =>
      currentLocation == route || currentLocation.startsWith('$route/');

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            context.go(route);
            onTap?.call();
          },
          hoverColor: AppColors.sidebarHover,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _isActive
                  ? AppColors.sidebarActive.withOpacity(0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: _isActive
                  ? Border.all(
                      color: AppColors.sidebarActive.withOpacity(0.4))
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: _isActive
                      ? AppColors.sidebarTextActive
                      : AppColors.sidebarText,
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight:
                        _isActive ? FontWeight.w600 : FontWeight.w400,
                    color: _isActive
                        ? AppColors.sidebarTextActive
                        : AppColors.sidebarText,
                  ),
                ),
                if (_isActive) ...[
                  const Spacer(),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.sidebarTextActive,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.sidebarText,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SidebarFooter extends StatelessWidget {
  const _SidebarFooter({required this.user, required this.ref});
  final dynamic user;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFF1E2A44), width: 1),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            child: Text(
              user?.fullName.isNotEmpty == true
                  ? user!.fullName[0].toUpperCase()
                  : 'U',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user?.fullName ?? 'User',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  user?.role ?? '',
                  style: const TextStyle(
                    color: AppColors.sidebarText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded,
                color: AppColors.sidebarText, size: 18),
            onPressed: () async {
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) context.go(AppRoutes.login);
            },
            tooltip: AppStrings.signOut,
          ),
        ],
      ),
    );
  }
}
