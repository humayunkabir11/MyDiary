import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:my_drivly/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_drivly/features/home/presentation/bloc/home_bloc.dart';

import 'core/config/routes/app_route.dart';
import 'core/config/strings/app_constants.dart';
import 'core/config/strings/app_strings.dart';
import 'core/config/theme/app_theme.dart';
import 'core/di/init_dependencies.dart';
import 'core/utils/dev_log.dart';
import 'global.dart';

void main() async {
  await runZonedGuarded<Future<void>>(
    () async {
      await Global.init(); // ✅ Initialize global setup

      runApp(
        EasyLocalization(
          supportedLocales: AppConstants.supportedLocales.values.toList(),
          path: AppConstants.translationPath,
          fallbackLocale: AppConstants.fallbackLocale,
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: sl<AuthBloc>()),
              BlocProvider.value(value: sl<HomeBloc>()),
            ],
            child: const MyApp(),
          ),
        ),
      );
    },
    (error, stackTrace) {
      // ✅ Log errors globally
      devLog(
        tag: "APPLICATION-ERROR",
        payload: {"error": "$error", "stackTrace": "$stackTrace"},
      );
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(402, 874),
      minTextAdapt: false,
      useInheritedMediaQuery: true,
      builder: (context, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: AppStrings.appName,
          theme: AppTheme.lightTheme,
          themeMode: ThemeMode.light,

          // ✅ Easy Localization integration
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,

          // ✅ Routing setup
          routeInformationParser: AppRoute.router.routeInformationParser,
          routerDelegate: AppRoute.router.routerDelegate,
          routeInformationProvider: AppRoute.router.routeInformationProvider,
        );
      },
    );
  }
}
