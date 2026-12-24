import 'package:flutter/material.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/error_monitoring/user_context_provider.dart';
import '../../../../core/shared.dart';
import 'home_drawer.dart';

/// The frame around the main tabs. It owns the bottom bar and the side
/// drawer, so both stay still while only the page inside changes.
class TabShell extends StatelessWidget {
  const TabShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  static final GlobalKey<ScaffoldState> _scaffoldKey =
      GlobalKey<ScaffoldState>();

  /// Opens the side drawer, returning false when no shell is on screen.
  static bool openDrawer() {
    final ScaffoldState? scaffold = _scaffoldKey.currentState;
    if (scaffold == null || !scaffold.mounted) return false;
    scaffold.openDrawer();
    return true;
  }

  static const List<String> _tabs = <String>[
    AppRoutes.home,
    AppRoutes.libraries,
    AppRoutes.authors,
    AppRoutes.userBooks,
  ];

  int get _index {
    final int i = _tabs.indexOf(location);
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final bool guest =
        !sl.isRegistered<UserContextProvider>() ||
        sl<UserContextProvider>().snapshot.subscriptionStatus != 'active';

    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      backgroundColor: context.appBackground,
      drawer: HomeDrawer(isGuest: guest),
      // Android 16 closes the app on back unless Flutter says it has something
      // to close, and an open drawer doesn't say so by itself.
      onDrawerChanged: (bool isOpen) =>
          NavigationNotification(canHandlePop: isOpen).dispatch(context),
      bottomNavigationBar: HomeBottomNav(
        currentIndex: _index,
        isGuest: guest,
        onTap: (int index, String route) {
          if (route != location) context.goTo(route);
        },
      ),
      body: child,
    );
  }
}
