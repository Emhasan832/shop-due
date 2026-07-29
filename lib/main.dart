import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/core.dart';
import 'data/data.dart';
import 'features/settings/presentation/providers/settings_providers.dart';
import 'router/router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.init();

  try {
    await Firebase.initializeApp(
      options: FirebaseConfig.defaultOptions,
    );
    AppLogger.info('Firebase initialized successfully');
  } catch (e, st) {
    AppLogger.error('Firebase initialization failed', e, st);
  }

  try {
    await HiveLocalSource.instance.init();
  } catch (e, st) {
    AppLogger.error('Hive initialization failed', e, st);
  }

  runApp(const ProviderScope(child: ShopDueApp()));
}

class ShopDueApp extends ConsumerWidget {
  const ShopDueApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settingsAsync = ref.watch(settingsProvider);
    final themeMode = settingsAsync.asData?.value.themeMode ?? ThemeModePreference.system;
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode == ThemeModePreference.light
          ? ThemeMode.light
          : themeMode == ThemeModePreference.dark
              ? ThemeMode.dark
              : ThemeMode.system,
      routerConfig: router,
    );
  }
}
