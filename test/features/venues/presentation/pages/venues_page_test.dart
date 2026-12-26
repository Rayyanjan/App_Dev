import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khelo/features/sports/domain/entities/sport.dart';
import 'package:khelo/features/sports/presentation/bloc/sports_cubit.dart';
import 'package:khelo/features/venues/domain/entities/venue.dart';
import 'package:khelo/features/venues/domain/entities/venue_filter.dart';
import 'package:khelo/features/venues/presentation/bloc/venues_bloc.dart';
import 'package:khelo/features/venues/presentation/bloc/venues_event.dart';
import 'package:khelo/features/venues/presentation/bloc/venues_state.dart';
import 'package:khelo/features/venues/presentation/pages/venues_page.dart';
import 'package:khelo/features/venues/presentation/widgets/venue_card.dart';
import 'package:mocktail/mocktail.dart';

class MockVenuesBloc extends MockBloc<VenuesEvent, VenuesState>
    implements VenuesBloc {}

class MockSportsCubit extends MockCubit<List<Sport>> implements SportsCubit {}

const futsal = Sport(
  id: 'futsal',
  name: 'Futsal',
  playersPerTeam: 5,
  defaultSlotMinutes: 60,
  roles: ['GK'],
  surfaces: ['Turf'],
  iconName: 'sports_soccer',
);

const venue = Venue(
  id: 'v1',
  ownerId: 'o1',
  name: 'Goal Arena',
  area: 'DHA',
  address: '',
  description: '',
  sportIds: ['futsal'],
  features: [],
  openHour: 8,
  closeHour: 24,
  isActive: true,
  ratingAvg: 4.5,
  minPricePerHour: 4000,
);

void main() {
  late MockVenuesBloc bloc;
  late MockSportsCubit sportsCubit;

  setUp(() {
    bloc = MockVenuesBloc();
    sportsCubit = MockSportsCubit();
    whenListen(
      sportsCubit,
      const Stream<List<Sport>>.empty(),
      initialState: const [futsal],
    );
  });

  Future<void> pumpPage(WidgetTester tester, VenuesState state) async {
    whenListen(bloc, const Stream<VenuesState>.empty(), initialState: state);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<VenuesBloc>.value(value: bloc),
            BlocProvider<SportsCubit>.value(value: sportsCubit),
          ],
          child: const VenuesPage(),
        ),
      ),
    );
    // pump(), not pumpAndSettle(): the loading spinner animates forever.
    await tester.pump();
  }

  testWidgets('shows a spinner while loading', (tester) async {
    await pumpPage(tester, const VenuesLoading(VenueFilter()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(VenueCard), findsNothing);
  });

  testWidgets('shows venue cards when loaded', (tester) async {
    await pumpPage(
      tester,
      const VenuesLoaded(VenueFilter(), venues: [venue], areas: ['DHA']),
    );

    expect(find.byType(VenueCard), findsOneWidget);
    expect(find.text('Goal Arena'), findsOneWidget);
    expect(find.text('From Rs 4,000 per hour'), findsOneWidget);
  });

  testWidgets('shows "No venues yet" when nothing is listed', (tester) async {
    await pumpPage(tester, const VenuesEmpty(VenueFilter(), areas: []));

    expect(find.text('No venues yet'), findsOneWidget);
    expect(find.text('Clear filters'), findsNothing);
  });

  testWidgets('shows "No matches" with a clear action when filtered',
      (tester) async {
    await pumpPage(
      tester,
      const VenuesEmpty(VenueFilter(query: 'zzz'), areas: []),
    );

    expect(find.text('No matches'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);
  });

  testWidgets('shows the error message and Retry re-subscribes',
      (tester) async {
    await pumpPage(
      tester,
      const VenuesError(VenueFilter(), 'Could not load venues.'),
    );

    expect(find.text('Could not load venues.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    verify(() => bloc.add(const VenuesSubscribed())).called(1);
  });
}