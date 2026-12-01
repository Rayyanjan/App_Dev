import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/grocery_item.dart';
import '../data/grocery_repository.dart';
import 'grocery_state.dart';

class GroceryCubit extends Cubit<GroceryState> {
  GroceryCubit(this._repo) : super(GroceryLoading());
  final GroceryRepository _repo;

  Future<void> load() async {
    emit(GroceryLoading());
    try {
      final items = await _repo.getAll();
      emit(items.isEmpty ? GroceryEmpty() : GroceryLoaded(items));
    } catch (e) {
      emit(GroceryError(e.toString()));
    }
  }

  Future<void> save(GroceryItem item) async {
    item.id == null ? await _repo.add(item) : await _repo.update(item);
    await load();
  }

  Future<void> toggleBought(GroceryItem item) async {
    await _repo.setBought(item.id!, !item.bought);
    await load();
  }

  Future<void> delete(GroceryItem item) async {
    await _repo.delete(item.id!);
    await load();
  }
}