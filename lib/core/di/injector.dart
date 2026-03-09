part of 'init_dependencies.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  ///register hive service
  await HiveService.instance.init();

  ///register secure storage service
  sl.registerLazySingleton(() => SecureStorageService());

  /// Internet Checker
  sl.registerLazySingleton(() => InternetConnection());

  /// rejister Connection Checker
  sl.registerLazySingleton<ConnectionChecker>(
    () => ConnectionCheckerImpl(sl()),
  );

  /// Api Client (Singleton with Toast access etc.)
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      baseUrl: ApiEndpoint.baseUrl,
      onLogout: () async {
        // Clean up on logout
        await HiveService.instance.clearAll();
        AppRoute.router.goNamed(RoutePath.loginPage);
      },
      getToken: () {
        return sl<SecureStorageService>().read(SecureKeys.accessToken);
      },
    ),
  );

  ///don't remove this comment
  //[FEATURE_INJECTORS]
  await TestInjector.init(); // registers Test feature

  await SplashInjector.init(); // registers Splash feature

  await HomeInjector.init(); // registers Home feature

  await AuthInjector.init(); // registers Auth feature

}
