import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_list/cubit/grocery_cubit.dart';
import 'package:grocery_list/cubit/grocery_state.dart';
import 'package:grocery_list/data/grocery_item.dart';
import 'package:grocery_list/ui/grocery_list_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockGroceryCubit extends MockCubit<GroceryState> implements GroceryCubit {}

void main() {
  late MockGroceryCubit cubit;
  const milk = GroceryItem(id: 1, name: 'Milk', quantity: 2, category: 'Dairy');

  setUpAll(() => registerFallbackValue(milk));
  setUp(() => cubit = MockGroceryCubit());

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpWidget(MaterialApp(
        home: BlocProvider<GroceryCubit>.value(value: cubit, child: const GroceryListScreen()),
      ));

  testWidgets('shows spinner while loading', (tester) async {
    when(() => cubit.state).thenReturn(GroceryLoading());
    await pumpScreen(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows items when loaded', (tester) async {
    when(() => cubit.state).thenReturn(const GroceryLoaded([milk]));
    await pumpScreen(tester);
    expect(find.text('Milk'), findsOneWidget);
  });

  testWidgets('shows empty message when no items', (tester) async {
    when(() => cubit.state).thenReturn(GroceryEmpty());
    await pumpScreen(tester);
    expect(find.text('No items yet'), findsOneWidget);
  });

  testWidgets('shows error message and retry button', (tester) async {
    when(() => cubit.state).thenReturn(const GroceryError('DB failed'));
    await pumpScreen(tester);
    expect(find.text('DB failed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('tapping checkbox calls toggleBought and UI updates', (tester) async {
    final controller = StreamController<GroceryState>();
    whenListen(cubit, controller.stream, initialState: const GroceryLoaded([milk]));
    when(() => cubit.toggleBought(any())).thenAnswer((_) async {});

    await pumpScreen(tester);
    expect(tester.widget<Checkbox>(find.byKey(const Key('bought_1'))).value, isFalse);

    await tester.tap(find.byKey(const Key('bought_1')));
    verify(() => cubit.toggleBought(milk)).called(1);

    controller.add(GroceryLoaded([milk.copyWith(bought: true)]));
    await tester.pump();

    expect(tester.widget<Checkbox>(find.byKey(const Key('bought_1'))).value, isTrue);
    await controller.close();
  });
}