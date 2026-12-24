import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quraaa/core/constants/app_routes.dart';
import 'package:quraaa/features/home/presentation/widget/tab_shell.dart';

void main() {
  testWidgets('back closes the open drawer instead of the app', (
    WidgetTester tester,
  ) async {
    bool? handlesBack;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handlesBack = call.arguments as bool;
        }
        return null;
      },
    );
    final GoRouter router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: <RouteBase>[
        ShellRoute(
          builder: (_, GoRouterState state, Widget child) =>
              TabShell(location: state.uri.path, child: child),
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const Text('home page'),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    TabShell.openDrawer();
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    expect(handlesBack, isTrue);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
    expect(handlesBack, isFalse);
  });
}
