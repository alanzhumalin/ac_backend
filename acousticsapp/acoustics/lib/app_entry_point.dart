import 'dart:async';
import 'package:acoustics/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/storage/secure_storage_service.dart';
import 'package:acoustics/core/router/app_router.dart';
import 'package:acoustics/core/widgets/splash_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:acoustics/core/cubit/theme_cubit.dart';
import 'package:acoustics/core/theme/custom_theme.dart';

class AppEntryPoint extends StatefulWidget {
  const AppEntryPoint({super.key});

  @override
  State<AppEntryPoint> createState() => _AppEntryPointState();
}

class _AppEntryPointState extends State<AppEntryPoint> {
  final _router = getIt<AppRouter>();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initNavigation();
  }

  Future<void> _initNavigation() async {
    await Future.delayed(const Duration(seconds: 2));

    final isLoggedIn = await getIt<SecureStorageService>().isLoggedIn();

    _router.replaceAll([
      isLoggedIn ? const MainShellRoute() : const LoginRoute(),
    ]);

    setState(() => _initialized = true);
  }

  @override
  Widget build(BuildContext context) {
    final themeData = context.watch<ThemeCubit>();

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          _router.replaceAll([const LoginRoute()]);
        }
      },
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: themeData.themeData,
        darkTheme: darkTheme,
        themeMode: context.watch<ThemeCubit>().state,
        routerConfig: _router.config(),
        builder: (_, child) => _initialized ? child! : const SplashScreen(),
      ),
    );
  }
}
