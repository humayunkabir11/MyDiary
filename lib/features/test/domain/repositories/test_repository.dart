import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../usecase/test_usecase.dart';
import '../../../../core/common/models/success_response.dart';

abstract class TestRepository {
  Future<Either<Failure, SuccessResponse?>> login(GetTestParams params);
}
