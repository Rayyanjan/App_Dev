import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/sport.dart';
import '../repositories/sport_repository.dart';

class GetSports implements UseCase<List<Sport>, NoParams> {
  final SportRepository repository;
  const GetSports(this.repository);

  @override
  Future<Either<Failure, List<Sport>>> call(NoParams params) =>
      repository.getSports();
}