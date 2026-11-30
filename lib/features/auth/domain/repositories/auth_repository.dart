import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../usecase/auth_usecase.dart';
import '../../../../core/common/models/success_response.dart';

abstract class AuthRepository {
  Future<Either<Failure, SuccessResponse?>> login(GetAuthParams params);
}
