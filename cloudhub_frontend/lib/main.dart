import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_theme.dart';
import 'core/router/app_router.dart';
import 'features/auth/providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: CloudHubApp()));
}

class CloudHubApp extends ConsumerStatefulWidget {
  const CloudHubApp({super.key});

  @override
  ConsumerState<CloudHubApp> createState() => _CloudHubAppState();
}

class _CloudHubAppState extends ConsumerState<CloudHubApp> {
  @override
  void initState() {
    super.initState();
    // Attempt to restore session from stored JWT
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authNotifierProvider.notifier).loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'CloudHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
