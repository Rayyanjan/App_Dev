import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:stream_transform/stream_transform.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_filter.dart';
import '../../domain/usecases/watch_venues.dart';
import 'venues_event.dart';
import 'venues_state.dart';

const searchDebounce = Duration(milliseconds: 300);

EventTransformer<E> _debounceRestartable<E>(Duration duration) =>
    (events, mapper) =>
        restartable<E>().call(events.debounce(duration), mapper);

class VenuesBloc extends Bloc<VenuesEvent, VenuesState> {
  final WatchVenues watchVenues;

  VenueFilter _filter = const VenueFilter();
  List<Venue>? _all; // latest snapshot for the selected sport

  VenuesBloc({required this.watchVenues})
      : super(const VenuesLoading(VenueFilter())) {
    on<VenuesSubscriptionEvent>(_onSubscription, transformer: restartable());
    on<SearchChanged>(
      _onSearch,
      transformer: _debounceRestartable(searchDebounce),
    );
    on<FilterChanged>(_onFilter);
  }

  Future<void> _onSubscription(
    VenuesSubscriptionEvent event,
    Emitter<VenuesState> emit,
  ) async {
    if (event is SportFilterChanged) {
      _filter = _filter.copyWith(
        sportId: event.sportId,
        clearSport: event.sportId == null,
      );
    }
    _all = null;
    emit(VenuesLoading(_filter));

    // Only the sport goes to the server. Search and the other filters are
    // applied to the cached list, so typing never re-queries Firestore.
        // Creating the stream can itself throw. Without this guard the handler
    // dies and the UI stays on the loading spinner forever.
    final Stream<Either<Failure, List<Venue>>> stream;
    try {
      stream = watchVenues(
        WatchVenuesParams(VenueFilter(sportId: _filter.sportId)),
      );
    } catch (_) {
      emit(VenuesError(_filter, 'Could not load venues.'));
      return;
    }

    // Only the sport goes to the server. Search and the other filters are
    // applied to the cached list, so typing never re-queries Firestore.
    await emit.forEach<Either<Failure, List<Venue>>>(
      stream,
      onData: (result) => result.fold(
        (failure) {
          _all = null;
          return VenuesError(_filter, failure.message);
        },
        (venues) {
          _all = venues;
          return _visible(venues);
        },
      ),
      onError: (_, _) => VenuesError(_filter, 'Could not load venues.'),
    );
  }

  void _onSearch(SearchChanged event, Emitter<VenuesState> emit) {
    _filter = _filter.copyWith(query: event.query);
    _refilter(emit);
  }

  void _onFilter(FilterChanged event, Emitter<VenuesState> emit) {
    _filter = _filter.copyWith(
      area: event.area,
      clearArea: event.area == null,
      maxPrice: event.maxPrice,
      clearMaxPrice: event.maxPrice == null,
      features: event.features,
    );
    _refilter(emit);
  }

  void _refilter(Emitter<VenuesState> emit) {
    final all = _all;
    if (all != null) emit(_visible(all));
  }

  VenuesState _visible(List<Venue> all) {
    final areas = all.map((v) => v.area).toSet().toList()..sort();
    final venues = WatchVenues.applyFilter(all, _filter);
    return venues.isEmpty
        ? VenuesEmpty(_filter, areas: areas)
        : VenuesLoaded(_filter, venues: venues, areas: areas);
  }
}