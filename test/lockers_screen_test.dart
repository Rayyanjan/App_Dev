import 'package:bloc_test/bloc_test.dart';
import 'package:final_exam/features/lockers/domain/presentation/lockers_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:final_exam/features/lockers/domain/entities/locker.dart';
import 'package:final_exam/features/lockers/presentation/lockers_screen.dart';

class MockLockersCubit extends MockCubit<LockersState>
    implements LockersCubit {}

void main() {
  testWidgets('shows the right button for each locker', (tester) async {
    final cubit = MockLockersCubit();
    whenListen(
      cubit,
      const Stream<LockersState>.empty(),
      initialState: const LockersLoaded([
        Locker(id: '1', number: 1),
        Locker(id: '2', number: 2, bookedBy: 'me'),
        Locker(id: '3', number: 3, bookedBy: 'other'),
      ]),
    );

    await tester.pumpWidget(MaterialApp(
      home: BlocProvider<LockersCubit>.value(
        value: cubit,
        child: LockersScreen(uid: 'me', onLogout: () {}),
      ),
    ));

    expect(find.text('Locker 3'), findsOneWidget);
    expect(find.text('Book'), findsOneWidget);
    expect(find.text('Release'), findsOneWidget);
  });
}