
import 'package:get/get.dart';

import '../../core/di/init_dependencies.dart';
import '../../core/network/connection_checker.dart';
import 'data/datasources/test_remote_data_source.dart';
import 'data/repositories/test_repository_impl.dart';
import 'domain/repositories/test_repository.dart';
import 'domain/usecase/test_usecase.dart';


import 'presentation/controllers/test_controller.dart';


class TestInjector {
  /// Initialize Test feature dependencies
  static Future<void> init() async {

    // Remote Data Source
    sl.registerLazySingleton<TestRemoteDataSource>(
      () => TestRemoteSourceImpl(
        apiClient: sl(), // Make sure ApiClient is already registered
      ),
    );

    // Repository
    sl.registerLazySingleton<TestRepository>(
      () => TestRepositoryImpl(
        remoteSource: sl<TestRemoteDataSource>(),
        connectionChecker: sl<ConnectionChecker>(),
      ),
    );

    // UseCase
    sl.registerLazySingleton(
      () => TestUseCase(
        testRepository: sl<TestRepository>(),
      ),
    );

    

    
    // GetX-controller
    Get.lazyPut<TestController>(
      () => TestController(testUseCase: sl<TestUseCase>()),
    );
    
  }
}
