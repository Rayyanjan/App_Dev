import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/sport.dart';

abstract class SportRepository {
  Future<Either<Failure, List<Sport>>> getSports();
  Future<Either<Failure, Sport>> getSportById(String id);
}