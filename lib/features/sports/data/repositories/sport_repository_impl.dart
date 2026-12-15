import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/sport.dart';
import '../../domain/repositories/sport_repository.dart';
import '../datasources/sport_remote_data_source.dart';

class SportRepositoryImpl implements SportRepository {
  final SportRemoteDataSource remote;
  const SportRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, List<Sport>>> getSports() => _guard(remote.getSports);

  @override
  Future<Either<Failure, Sport>> getSportById(String id) =>
      _guard(() => remote.getSportById(id));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on NotFoundException {
      return const Left(NotFoundFailure('Sport not found.'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}