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

  final hiveResult = await HiveService.instance.init();
  hiveResult.fold(
    (_) => AppLogger.info('Hive initialized successfully'),
    (failure) => AppLogger.error('Hive initialization failed: ${failure.message}'),
  );

  runApp(const ProviderScope(child: ShopDueApp()));
}

final class _ErrorWidget extends StatelessWidget {
  final FlutterErrorDetails details;

  const _ErrorWidget(this.details);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Something went wrong',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Please restart the app',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
      builder: (context, child) {
        ErrorWidget.builder = (details) {
          AppLogger.error('Flutter error', details.exception, details.stack);
          return _ErrorWidget(details);
        };
        return child!;
      },
    );
  }
}
