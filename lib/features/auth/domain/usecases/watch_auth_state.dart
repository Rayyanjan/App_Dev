import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class WatchAuthState implements StreamUseCase<AppUser?, NoParams> {
  final AuthRepository repository;
  const WatchAuthState(this.repository);

  @override
  Stream<Either<Failure, AppUser?>> call(NoParams params) =>
      repository.watchAuthState();
}