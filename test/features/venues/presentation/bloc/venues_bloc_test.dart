import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/venues/domain/entities/venue.dart';
import 'package:khelo/features/venues/domain/entities/venue_filter.dart';
import 'package:khelo/features/venues/domain/usecases/watch_venues.dart';
import 'package:khelo/features/venues/presentation/bloc/venues_bloc.dart';
import 'package:khelo/features/venues/presentation/bloc/venues_event.dart';
import 'package:khelo/features/venues/presentation/bloc/venues_state.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchVenues extends Mock implements WatchVenues {}

Venue venue(String id, String name, String area) => Venue(
      id: id,
      ownerId: 'o1',
      name: name,
      area: area,
      address: '',
      description: '',
      sportIds: const ['futsal'],
      features: const [],
      openHour: 8,
      closeHour: 24,
      isActive: true,
      ratingAvg: 4.5,
      minPricePerHour: 3000,
    );

void main() {
  late MockWatchVenues watchVenues;

  final venues = [
    venue('1', 'Goal Arena', 'DHA'),
    venue('2', 'Padel Hub', 'Clifton'),
  ];
  const areas = ['Clifton', 'DHA'];

  setUpAll(() {
    registerFallbackValue(const WatchVenuesParams(VenueFilter()));
  });

  setUp(() {
    watchVenues = MockWatchVenues();
  });

  VenuesBloc build() => VenuesBloc(watchVenues: watchVenues);

  // Every subscription first emits VenuesLoading (Bloc lets the first emit
  // through even when it equals the initial state), then the result.

  blocTest<VenuesBloc, VenuesState>(
    'emits [Loading, Loaded] when the stream delivers venues',
    build: () {
      when(() => watchVenues(any())).thenAnswer(
        (_) => Stream.value(Right<Failure, List<Venue>>(venues)),
      );
      return build();
    },
    act: (bloc) => bloc.add(const VenuesSubscribed()),
    expect: () => [
      const VenuesLoading(VenueFilter()),
      VenuesLoaded(const VenueFilter(), venues: venues, areas: areas),
    ],
  );

  blocTest<VenuesBloc, VenuesState>(
    'emits [Loading, Error] when the repository returns a failure',
    build: () {
      when(() => watchVenues(any())).thenAnswer(
        (_) => Stream.value(
            const Left<Failure, List<Venue>>(ServerFailure('boom'))),
      );
      return build();
    },
    act: (bloc) => bloc.add(const VenuesSubscribed()),
    expect: () => [
      const VenuesLoading(VenueFilter()),
      const VenuesError(VenueFilter(), 'boom'),
    ],
  );

  blocTest<VenuesBloc, VenuesState>(
    'emits [Loading, Error] instead of hanging when creating the stream throws',
    build: () {
      when(() => watchVenues(any())).thenThrow(Exception('type error'));
      return build();
    },
    act: (bloc) => bloc.add(const VenuesSubscribed()),
    expect: () => [
      const VenuesLoading(VenueFilter()),
      const VenuesError(VenueFilter(), 'Could not load venues.'),
    ],
  );

  blocTest<VenuesBloc, VenuesState>(
    'search with no match ends in VenuesEmpty',
    build: () {
      when(() => watchVenues(any())).thenAnswer(
        (_) => Stream.value(Right<Failure, List<Venue>>(venues)),
      );
      return build();
    },
    act: (bloc) async {
      bloc.add(const VenuesSubscribed());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const SearchChanged('zzz'));
    },
    wait: const Duration(milliseconds: 500), // outlasts the 300 ms debounce
    expect: () => [
      const VenuesLoading(VenueFilter()),
      VenuesLoaded(const VenueFilter(), venues: venues, areas: areas),
      const VenuesEmpty(VenueFilter(query: 'zzz'), areas: areas),
    ],
  );

  blocTest<VenuesBloc, VenuesState>(
    'changing the sport filter re-queries with that sport',
    build: () {
      when(() => watchVenues(any())).thenAnswer(
        (_) => Stream.value(Right<Failure, List<Venue>>(venues)),
      );
      return build();
    },
    act: (bloc) async {
      bloc.add(const VenuesSubscribed());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const SportFilterChanged('padel'));
    },
    wait: const Duration(milliseconds: 100),
    verify: (_) {
      verify(() => watchVenues(
            const WatchVenuesParams(VenueFilter(sportId: 'padel')),
          )).called(1);
    },
  );
}