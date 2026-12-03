import 'package:flutter_bloc/flutter_bloc.dart';
import 'api_service.dart';
import 'database_helper.dart';
import 'product.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ApiService api;
  final DatabaseHelper db;

  ProductBloc(this.api, this.db) : super(const ProductState()) {
    on<LoadProducts>(_onLoad);
    on<FilterByCategory>(_onFilter);
    on<SearchProducts>(_onSearch);
  }

  List<String> _categoriesFrom(List<Product> products) =>
      products.map((p) => p.category).toSet().toList();

  List<Product> _applyCategory(List<Product> products) {
    final cat = state.selectedCategory;
    return cat == null
        ? products
        : products.where((p) => p.category == cat).toList();
  }

  Future<void> _onLoad(LoadProducts e, Emitter<ProductState> emit) async {
    // 1. Local first: show the cache immediately
    final cached = await db.getCachedProducts();
    if (cached.isNotEmpty) {
      emit(state.copyWith(
        loading: false,
        error: null,
        allProducts: cached,
        visibleProducts: _applyCategory(cached),
        categories: _categoriesFrom(cached),
      ));
    } else {
      emit(state.copyWith(loading: true, error: null));
    }

    // 2. Network second: refresh in the background
    try {
      final fresh = await api.fetchAllProducts();
      await db.cacheProducts(fresh);
      print('Cached ${fresh.length} products');

      List<String> categories;
      try {
        categories = await api.fetchCategories();
      } catch (_) {
        categories = _categoriesFrom(fresh);
      }

      emit(state.copyWith(
        loading: false,
        error: null,
        allProducts: fresh,
        visibleProducts: _applyCategory(fresh),
        categories: categories,
      ));
    } catch (_) {
      // Only show an error if there was nothing cached to fall back on
      if (cached.isEmpty) {
        emit(state.copyWith(loading: false, error: 'Failed to load products'));
      }
    }
  }

  void _onFilter(FilterByCategory e, Emitter<ProductState> emit) {
    final filtered = e.category == null
        ? state.allProducts
        : state.allProducts.where((p) => p.category == e.category).toList();
    emit(state.copyWith(
      selectedCategory: e.category,
      clearCategory: e.category == null,
      visibleProducts: filtered,
    ));
  }

  void _onSearch(SearchProducts e, Emitter<ProductState> emit) {
    final base = state.selectedCategory == null
        ? state.allProducts
        : state.allProducts
            .where((p) => p.category == state.selectedCategory)
            .toList();
    final filtered = e.query.isEmpty
        ? base
        : base
            .where((p) =>
                p.title.toLowerCase().contains(e.query.toLowerCase()))
            .toList();
    emit(state.copyWith(visibleProducts: filtered));
  }
}