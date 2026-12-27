import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/venues/domain/entities/venue.dart';
import 'package:khelo/features/venues/domain/repositories/venue_repository.dart';
import 'package:khelo/features/venues/domain/usecases/save_venue.dart';
import 'package:mocktail/mocktail.dart';

class MockVenueRepository extends Mock implements VenueRepository {}

Venue venue({
  String ownerId = 'me',
  String name = 'Goal Arena',
  String area = 'DHA',
  List<String> sports = const ['futsal'],
  int open = 8,
  int close = 24,
}) =>
    Venue(
      id: '',
      ownerId: ownerId,
      name: name,
      area: area,
      address: '',
      description: '',
      sportIds: sports,
      features: const [],
      openHour: open,
      closeHour: close,
      isActive: true,
      ratingAvg: 0,
      minPricePerHour: 0,
    );

void main() {
  late MockVenueRepository repository;
  late SaveVenue useCase;

  Failure failureOf(Either<Failure, Venue> result) =>
      result.fold((f) => f, (_) => fail('expected a failure'));

  setUpAll(() {
    registerFallbackValue(venue());
  });

  setUp(() {
    repository = MockVenueRepository();
    useCase = SaveVenue(repository);
  });

  test('saves a valid venue owned by the user', () async {
    when(() => repository.saveVenue(any())).thenAnswer(
      (inv) async =>
          Right<Failure, Venue>(inv.positionalArguments.first as Venue),
    );

    final result =
        await useCase(SaveVenueParams(venue: venue(), userId: 'me'));

    expect(result.isRight(), true);
    verify(() => repository.saveVenue(any())).called(1);
  });

  test('refuses to save a venue owned by someone else', () async {
    final result = await useCase(
      SaveVenueParams(venue: venue(ownerId: 'other'), userId: 'me'),
    );

    expect(failureOf(result), isA<PermissionFailure>());
    verifyZeroInteractions(repository);
  });

  test('rejects an empty name', () async {
    final result = await useCase(
      SaveVenueParams(venue: venue(name: '   '), userId: 'me'),
    );

    expect(failureOf(result), isA<ValidationFailure>());
    verifyZeroInteractions(repository);
  });

  test('rejects a venue with no sport', () async {
    final result = await useCase(
      SaveVenueParams(venue: venue(sports: const []), userId: 'me'),
    );

    expect(failureOf(result), isA<ValidationFailure>());
    verifyZeroInteractions(repository);
  });

  test('rejects closing time before opening time', () async {
    final result = await useCase(
      SaveVenueParams(venue: venue(open: 20, close: 10), userId: 'me'),
    );

    expect(failureOf(result), isA<ValidationFailure>());
    verifyZeroInteractions(repository);
  });
}