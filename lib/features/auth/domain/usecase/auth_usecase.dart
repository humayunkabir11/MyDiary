import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';
import '../../data/models/auth_response.dart';


class AuthUseCase implements UseCase<AuthResponse, GetAuthParams> {
  final AuthRepository? authRepository;
  AuthUseCase({this.authRepository});
  @override
  Future<Either<Failure, AuthResponse>> call(GetAuthParams params) {
    // TODO: implement call
    throw UnimplementedError();
  }

}

class GetAuthParams{
  final String? path;
  final Map<String, dynamic>? query;
  final Map<String, dynamic>? body;

  GetAuthParams({
    this.path,
    this.query,
    this.body,
  });
}