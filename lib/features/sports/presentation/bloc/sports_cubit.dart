import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/sport.dart';
import '../../domain/usecases/get_sports.dart';

class SportsCubit extends Cubit<List<Sport>> {
  final GetSports getSports;
  SportsCubit({required this.getSports}) : super(const []);

  Future<void> load() async {
    final result = await getSports(const NoParams());
    if (isClosed) return;
    // If this fails, only the "All" chip shows; the venue list still works.
    result.fold((_) {}, emit);
  }
}