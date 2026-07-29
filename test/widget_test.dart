import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:shop_due/features/auth/presentation/providers/auth_providers.dart';
import 'package:shop_due/features/auth/presentation/screens/splash_screen.dart';

Widget _createTestApp() {
  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, s) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, s) => const Scaffold(body: Text('Login Screen')),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, s) => const Scaffold(body: Text('Profile Screen')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      currentUserProvider.overrideWithValue(null),
    ],
    child: MaterialApp.router(
      routerConfig: router,
    ),
  );
}

void main() {
  testWidgets('Splash screen renders and navigates to login when unauthenticated',
      (WidgetTester tester) async {
    await tester.pumpWidget(_createTestApp());
    expect(find.text('Shop Due'), findsOneWidget);
    expect(find.text('Your trusted marketplace'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Login Screen'), findsOneWidget);
  });
}
