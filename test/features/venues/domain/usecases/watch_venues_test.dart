import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/venues/domain/entities/venue.dart';
import 'package:khelo/features/venues/domain/entities/venue_filter.dart';
import 'package:khelo/features/venues/domain/repositories/venue_repository.dart';
import 'package:khelo/features/venues/domain/usecases/watch_venues.dart';
import 'package:mocktail/mocktail.dart';

class MockVenueRepository extends Mock implements VenueRepository {}

Venue venue({
  required String id,
  required String name,
  String area = 'DHA',
  double price = 3000,
  List<String> sports = const ['futsal'],
  List<String> features = const [],
}) =>
    Venue(
      id: id,
      ownerId: 'o1',
      name: name,
      area: area,
      address: '',
      description: '',
      sportIds: sports,
      features: features,
      openHour: 8,
      closeHour: 24,
      isActive: true,
      ratingAvg: 4.5,
      minPricePerHour: price,
    );

void main() {
  late MockVenueRepository repository;
  late WatchVenues useCase;

  final venues = [
    venue(id: '1', name: 'Goal Arena', area: 'DHA', price: 4000,
        features: ['floodlights', 'parking']),
    venue(id: '2', name: 'Padel Hub', area: 'Clifton', price: 6000,
        sports: ['padel'], features: ['floodlights']),
    venue(id: '3', name: 'City Nets', area: 'Gulshan', price: 2000,
        sports: ['cricket']),
  ];

  setUp(() {
    repository = MockVenueRepository();
    useCase = WatchVenues(repository);
  });

  group('applyFilter', () {
    test('empty filter returns everything', () {
      expect(WatchVenues.applyFilter(venues, const VenueFilter()), venues);
    });

    test('search matches name case-insensitively', () {
      final result =
          WatchVenues.applyFilter(venues, const VenueFilter(query: 'padel'));
      expect(result.map((v) => v.id), ['2']);
    });

    test('search also matches area', () {
      final result =
          WatchVenues.applyFilter(venues, const VenueFilter(query: 'clifton'));
      expect(result.map((v) => v.id), ['2']);
    });

    test('max price excludes expensive venues', () {
      final result =
          WatchVenues.applyFilter(venues, const VenueFilter(maxPrice: 4000));
      expect(result.map((v) => v.id), ['1', '3']);
    });

    test('feature filter requires every selected facility', () {
      final result = WatchVenues.applyFilter(
        venues,
        const VenueFilter(features: {'floodlights', 'parking'}),
      );
      expect(result.map((v) => v.id), ['1']);
    });

    test('no match returns an empty list', () {
      final result =
          WatchVenues.applyFilter(venues, const VenueFilter(query: 'zzz'));
      expect(result, isEmpty);
    });
  });

  group('WatchVenues', () {
    test('asks the repository for the selected sport and filters the result',
        () async {
      when(() => repository.watchVenues(sportId: 'futsal')).thenAnswer(
        (_) => Stream.value(Right<Failure, List<Venue>>(venues)),
      );

      final result = await useCase(
        const WatchVenuesParams(VenueFilter(sportId: 'futsal', maxPrice: 4500)),
      ).first;

      expect(result.getOrElse((_) => []).map((v) => v.id), ['1', '3']);
      verify(() => repository.watchVenues(sportId: 'futsal')).called(1);
    });

    test('passes a repository failure through', () async {
      when(() => repository.watchVenues(sportId: null)).thenAnswer(
        (_) => Stream.value(const Left<Failure, List<Venue>>(ServerFailure())),
      );

      final result =
          await useCase(const WatchVenuesParams(VenueFilter())).first;

      expect(result, const Left<Failure, List<Venue>>(ServerFailure()));
    });
  });
}