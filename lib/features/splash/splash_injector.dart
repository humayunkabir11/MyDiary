
import '../../core/di/init_dependencies.dart';
import '../../core/network/connection_checker.dart';
import 'data/datasources/splash_remote_data_source.dart';
import 'data/repositories/splash_repository_impl.dart';
import 'domain/repositories/splash_repository.dart';
import 'domain/usecase/splash_usecase.dart';

import 'presentation/bloc/splash_bloc.dart';



class SplashInjector {
  /// Initialize Splash feature dependencies
  static Future<void> init() async {

    // Remote Data Source
    sl.registerLazySingleton<SplashRemoteDataSource>(
      () => SplashRemoteSourceImpl(
        apiClient: sl(), // Make sure ApiClient is already registered
      ),
    );

    // Repository
    sl.registerLazySingleton<SplashRepository>(
      () => SplashRepositoryImpl(
        remoteSource: sl<SplashRemoteDataSource>(),
        connectionChecker: sl<ConnectionChecker>(),
      ),
    );

    // UseCase
    sl.registerLazySingleton(
      () => SplashUseCase(
        splashRepository: sl<SplashRepository>(),
      ),
    );

    
    // Bloc
    sl.registerFactory(
      () => SplashBloc(
        splashUseCase: sl<SplashUseCase>(),
      ),
    );
    

    
  }
}
