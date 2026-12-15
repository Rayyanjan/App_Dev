import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/sport.dart';
import '../repositories/sport_repository.dart';

class GetSportById implements UseCase<Sport, SportIdParams> {
  final SportRepository repository;
  const GetSportById(this.repository);

  @override
  Future<Either<Failure, Sport>> call(SportIdParams params) =>
      repository.getSportById(params.id);
}

class SportIdParams extends Equatable {
  final String id;
  const SportIdParams(this.id);

  @override
  List<Object?> get props => [id];
}