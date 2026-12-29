import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:final_exam/features/lockers/domain/entities/locker.dart';
import 'package:final_exam/features/lockers/domain/repositories/locker_repository.dart';
import 'package:final_exam/features/lockers/domain/usecases/book_locker.dart';
import 'package:final_exam/features/lockers/domain/usecases/release_locker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class LockersState extends Equatable {
  const LockersState();
  @override
  List<Object?> get props => [];
}

class LockersLoading extends LockersState {}

class LockersEmpty extends LockersState {}

class LockersError extends LockersState {}

class LockersLoaded extends LockersState {
  const LockersLoaded(this.lockers);
  final List<Locker> lockers;
  @override
  List<Object?> get props => [lockers];
}

class LockersCubit extends Cubit<LockersState> {
  LockersCubit(LockerRepository repository)
      : _book = BookLocker(repository),
        _release = ReleaseLocker(repository),
        super(LockersLoading()) {
    _sub = repository.watchLockers().listen(
          (list) =>
              emit(list.isEmpty ? LockersEmpty() : LockersLoaded(list)),
          onError: (_) => emit(LockersError()),
        );
  }

  final BookLocker _book;
  final ReleaseLocker _release;
  late final StreamSubscription<List<Locker>> _sub;

  Future<String?> book(String id, String uid) => _try(() => _book(id, uid));

  Future<String?> release(String id, String uid) =>
      _try(() => _release(id, uid));

  Future<String?> _try(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on LockerException catch (e) {
      return e.message;
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}