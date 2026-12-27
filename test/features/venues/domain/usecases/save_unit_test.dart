import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/venues/domain/entities/venue.dart';
import 'package:khelo/features/venues/domain/entities/venue_unit.dart';
import 'package:khelo/features/venues/domain/repositories/venue_repository.dart';
import 'package:khelo/features/venues/domain/usecases/save_unit.dart';
import 'package:mocktail/mocktail.dart';

class MockVenueRepository extends Mock implements VenueRepository {}

const testVenue = Venue(
  id: 'v1',
  ownerId: 'me',
  name: 'Goal Arena',
  area: 'DHA',
  address: '',
  description: '',
  sportIds: ['futsal', 'cricket'],
  features: [],
  openHour: 8,
  closeHour: 24,
  isActive: true,
  ratingAvg: 0,
  minPricePerHour: 0,
);

VenueUnit unit({
  String venueId = 'v1',
  String name = 'Court 1',
  List<String> sports = const ['futsal'],
  double price = 4000,
  int slot = 60,
}) =>
    VenueUnit(
      id: '',
      venueId: venueId,
      name: name,
      sportIds: sports,
      surface: 'Turf',
      pricePerHour: price,
      slotMinutes: slot,
      isActive: true,
    );

void main() {
  late MockVenueRepository repository;
  late SaveUnit useCase;

  Failure failureOf(Either<Failure, VenueUnit> result) =>
      result.fold((f) => f, (_) => fail('expected a failure'));

  SaveUnitParams params(VenueUnit u, {String userId = 'me'}) =>
      SaveUnitParams(unit: u, venue: testVenue, userId: userId);

  setUpAll(() {
    registerFallbackValue(unit());
  });

  setUp(() {
    repository = MockVenueRepository();
    useCase = SaveUnit(repository);
  });

  test('saves a valid court', () async {
    when(() => repository.saveUnit(any())).thenAnswer(
      (inv) async =>
          Right<Failure, VenueUnit>(inv.positionalArguments.first as VenueUnit),
    );

    final result = await useCase(params(unit()));

    expect(result.isRight(), true);
    verify(() => repository.saveUnit(any())).called(1);
  });

  test('refuses when the venue belongs to someone else', () async {
    final result = await useCase(params(unit(), userId: 'other'));

    expect(failureOf(result), isA<PermissionFailure>());
    verifyZeroInteractions(repository);
  });

  test('rejects a sport the venue does not offer', () async {
    final result = await useCase(params(unit(sports: const ['padel'])));

    expect(failureOf(result), isA<ValidationFailure>());
    verifyZeroInteractions(repository);
  });

  test('rejects a price of zero or less', () async {
    final result = await useCase(params(unit(price: 0)));

    expect(failureOf(result), isA<ValidationFailure>());
    verifyZeroInteractions(repository);
  });

  test('rejects a slot length outside 15 to 240 minutes', () async {
    final result = await useCase(params(unit(slot: 5)));

    expect(failureOf(result), isA<ValidationFailure>());
    verifyZeroInteractions(repository);
  });
}