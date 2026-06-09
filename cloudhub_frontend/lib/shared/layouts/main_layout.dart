import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/responsive_utils.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../widgets/app_sidebar.dart';

class MainLayout extends ConsumerStatefulWidget {
  const MainLayout({super.key, required this.child, required this.title});

  final Widget child;
  final String title;

  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final isMobile = ResponsiveUtils.isMobile(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundLight,
      drawer: isDesktop
          ? null
          : Drawer(
              width: 256,
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: AppSidebar(
                onNavTap: () => _scaffoldKey.currentState?.closeDrawer(),
              ),
            ),
      body: Row(
        children: [
          if (isDesktop)
            const AppSidebar(),
          Expanded(
            child: Column(
              children: [
                _TopBar(
                  title: widget.title,
                  showMenuButton: !isDesktop,
                  scaffoldKey: _scaffoldKey,
                ),
                Expanded(
                  child: widget.child,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isMobile ? _BottomNav() : null,
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({
    required this.title,
    required this.showMenuButton,
    required this.scaffoldKey,
  });

  final String title;
  final bool showMenuButton;
  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (showMenuButton)
            IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: () => scaffoldKey.currentState?.openDrawer(),
            ),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => _showNotificationsSheet(context),
            tooltip: 'Notifications',
          ),
          const SizedBox(width: 4),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.go(AppRoutes.dashboard),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary,
              child: Text(
                user?.fullName.isNotEmpty == true
                    ? user!.fullName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showNotificationsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _NotificationsSheet(),
  );
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('Notifications',
                  style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ],
          ),
          const SizedBox(height: 32),
          const Icon(Icons.notifications_none_rounded,
              size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text('No new notifications',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text("You're all caught up!",
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _BottomNav extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;

    final items = [
      (Icons.dashboard_rounded, 'Dashboard', AppRoutes.dashboard),
      (Icons.dns_rounded, 'Websites', AppRoutes.websites),
      (Icons.language_rounded, 'Domains', AppRoutes.domains),
      (Icons.headset_mic_rounded, 'Support', AppRoutes.support),
      (Icons.security_rounded, 'Security', AppRoutes.security),
    ];

    int currentIndex = items
        .indexWhere((item) => location.startsWith(item.$3));
    if (currentIndex < 0) currentIndex = 0;

    return NavigationBar(
      selectedIndex: currentIndex,
      backgroundColor: AppColors.sidebarBg,
      indicatorColor: AppColors.sidebarActive.withOpacity(0.3),
      onDestinationSelected: (i) => context.go(items[i].$3),
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      destinations: items
          .map((item) => NavigationDestination(
                icon: Icon(item.$1,
                    color: AppColors.sidebarText),
                selectedIcon: Icon(item.$1,
                    color: AppColors.sidebarTextActive),
                label: item.$2,
              ))
          .toList(),
    );
  }
}
