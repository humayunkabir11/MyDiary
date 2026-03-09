import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/test_repository.dart';
import '../../data/models/test_response.dart';


class TestUseCase implements UseCase<TestResponse, GetTestParams> {
  final TestRepository? testRepository;
  TestUseCase({this.testRepository});
  @override
  Future<Either<Failure, TestResponse>> call(GetTestParams params) {
    // TODO: implement call
    throw UnimplementedError();
  }

}

class GetTestParams{
  final String? path;
  final Map<String, dynamic>? query;
  final Map<String, dynamic>? body;

  GetTestParams({
    this.path,
    this.query,
    this.body,
  });
}