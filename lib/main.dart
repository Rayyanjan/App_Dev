import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'cubit/grocery_cubit.dart';
import 'data/grocery_repository.dart';
import 'ui/grocery_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await GroceryRepository.open(p.join(await getDatabasesPath(), 'grocery.db'));
  runApp(MyApp(repo: GroceryRepository(db)));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.repo});
  final GroceryRepository repo;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Grocery List',
        home: BlocProvider(
          create: (_) => GroceryCubit(repo)..load(),
          child: const GroceryListScreen(),
        ),
      );
}