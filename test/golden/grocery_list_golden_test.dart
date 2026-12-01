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
  testWidgets('loaded list with 3 seeded items matches golden', (tester) async {
    final cubit = MockGroceryCubit();
    when(() => cubit.state).thenReturn(const GroceryLoaded([
      GroceryItem(id: 1, name: 'Milk', quantity: 2, category: 'Dairy'),
      GroceryItem(id: 2, name: 'Bread', quantity: 1, category: 'Bakery', bought: true),
      GroceryItem(id: 3, name: 'Apples', quantity: 6, category: 'Produce'),
    ]));

    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: BlocProvider<GroceryCubit>.value(value: cubit, child: const GroceryListScreen()),
    ));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/grocery_list_loaded.png'),
    );
  });
}