import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/venues/domain/entities/venue.dart';
import 'package:khelo/features/venues/domain/repositories/venue_repository.dart';
import 'package:khelo/features/venues/domain/usecases/watch_venues.dart';
import 'package:khelo/features/venues/presentation/bloc/venues_bloc.dart';
import 'package:khelo/features/venues/presentation/bloc/venues_event.dart';
import 'package:khelo/features/venues/presentation/bloc/venues_state.dart';
import 'package:mocktail/mocktail.dart';

class MockVenueRepository extends Mock implements VenueRepository {}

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
      ratingAvg: 4,
      minPricePerHour: 3000,
    );

void main() {
  late MockVenueRepository repository;
  late StreamController<Either<Failure, List<Venue>>> allSports;
  late StreamController<Either<Failure, List<Venue>>> padel;

  final venues = [
    venue('1', 'Arena One', 'Clifton'),
    venue('2', 'Goal Zone', 'DHA'),
  ];

  setUp(() {
    repository = MockVenueRepository();
    allSports = StreamController();
    padel = StreamController();
    when(() => repository.watchVenues(sportId: null))
        .thenAnswer((_) => allSports.stream);
    when(() => repository.watchVenues(sportId: 'padel'))
        .thenAnswer((_) => padel.stream);
  });

  VenuesBloc build() => VenuesBloc(watchVenues: WatchVenues(repository));

  Future<void> tick([int ms = 0]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  Future<void> subscribeWith(
    VenuesBloc bloc,
    Either<Failure, List<Venue>> result,
  ) async {
    bloc.add(const VenuesSubscribed());
    await tick();
    allSports.add(result);
    await tick();
  }

  blocTest<VenuesBloc, VenuesState>(
    'emits loading then loaded',
    build: build,
    act: (bloc) => subscribeWith(bloc, Right(venues)),
    expect: () => [isA<VenuesLoading>(), isA<VenuesLoaded>()],
  );

  blocTest<VenuesBloc, VenuesState>(
    'emits empty when there are no venues',
    build: build,
    act: (bloc) => subscribeWith(bloc, const Right([])),
    expect: () => [isA<VenuesLoading>(), isA<VenuesEmpty>()],
  );

  blocTest<VenuesBloc, VenuesState>(
    'emits error with the failure message',
    build: build,
    act: (bloc) => subscribeWith(bloc, const Left(NetworkFailure())),
    expect: () => [
      isA<VenuesLoading>(),
      isA<VenuesError>()
          .having((s) => s.message, 'message', 'No internet connection.'),
    ],
  );

  blocTest<VenuesBloc, VenuesState>(
    'debounces search and filters without re-querying',
    build: build,
    act: (bloc) async {
      await subscribeWith(bloc, Right(venues));
      bloc
        ..add(const SearchChanged('d'))
        ..add(const SearchChanged('dh'))
        ..add(const SearchChanged('dha'));
      await tick(400);
    },
    skip: 2,
    expect: () => [
      isA<VenuesLoaded>()
          .having((s) => s.venues.single.name, 'name', 'Goal Zone'),
    ],
    verify: (_) {
      verify(() => repository.watchVenues(sportId: null)).called(1);
    },
  );

  blocTest<VenuesBloc, VenuesState>(
    'changing sport cancels the old subscription',
    build: build,
    act: (bloc) async {
      await subscribeWith(bloc, Right(venues));
      bloc.add(const SportFilterChanged('padel'));
      await tick();
      padel.add(const Right([]));
      await tick();
    },
    skip: 2,
    expect: () => [isA<VenuesLoading>(), isA<VenuesEmpty>()],
    verify: (_) => expect(allSports.hasListener, isFalse),
  );
}