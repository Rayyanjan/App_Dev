import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class LogOut implements UseCase<Unit, NoParams> {
  final AuthRepository repository;
  const LogOut(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => repository.logOut();
}