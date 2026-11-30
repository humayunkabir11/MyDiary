
import '../../core/di/init_dependencies.dart';
import '../../core/network/connection_checker.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecase/auth_usecase.dart';

import 'presentation/bloc/auth_bloc.dart';



class AuthInjector {
  /// Initialize Auth feature dependencies
  static Future<void> init() async {

    // Remote Data Source
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteSourceImpl(
        apiClient: sl(), // Make sure ApiClient is already registered
      ),
    );

    // Repository
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteSource: sl<AuthRemoteDataSource>(),
        connectionChecker: sl<ConnectionChecker>(),
      ),
    );

    // UseCase
    sl.registerLazySingleton(
      () => AuthUseCase(
        authRepository: sl<AuthRepository>(),
      ),
    );

    
    // Bloc
    sl.registerFactory(
      () => AuthBloc(
        authUseCase: sl<AuthUseCase>(),
      ),
    );
    

    
  }
}
