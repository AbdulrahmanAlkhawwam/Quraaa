import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../auth/auth.dart';
import '../logic/settings_bloc.dart';
import '../logic/library_registration_cubit.dart';
import '../widget/library_registration_listener.dart';
import '../widget/settings_view.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final Future<bool> _guestSession = sl<AuthLocalDataSource>()
      .isAuthenticatedSession()
      .then((bool isAuthenticated) => !isAuthenticated);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _guestSession,
      builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final bool isGuest = snapshot.data!;
        final Widget settings = BlocProvider<SettingsBloc>(
          create: (_) => sl<SettingsBloc>()..add(const SettingsStarted()),
          child: SettingsView(isGuest: isGuest),
        );

        if (!isGuest) {
          return settings;
        }

        final Widget guestSettings = settings;
        if (!sl.isRegistered<LibraryRegistrationCubit>()) {
          return guestSettings;
        }
        return BlocProvider<LibraryRegistrationCubit>(
          create: (_) => sl<LibraryRegistrationCubit>(),
          child: LibraryRegistrationListener(child: guestSettings),
        );
      },
    );
  }
}
