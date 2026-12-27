import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/book_slot.dart';
import 'booking_state.dart';

/// One-shot action, so a Cubit fits: call book(), watch the states.
class BookingCubit extends Cubit<BookingState> {
  final BookSlot bookSlot;

  BookingCubit({required this.bookSlot}) : super(const BookingIdle());

  Future<void> book(BookSlotParams params) async {
    if (state is BookingInProgress) return; // ignores a double tap
    emit(const BookingInProgress());
    final result = await bookSlot(params);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        BookingFailure(failure.message, slotTaken: failure is SlotTakenFailure),
      ),
      (booking) => emit(BookingSuccess(booking)),
    );
  }

  void reset() => emit(const BookingIdle());
}