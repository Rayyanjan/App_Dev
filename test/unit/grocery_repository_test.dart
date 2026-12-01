import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_list/data/grocery_item.dart';
import 'package:grocery_list/data/grocery_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late GroceryRepository repo;

  setUp(() async {
    db = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(version: 1, onCreate: (db, _) => GroceryRepository.createSchema(db)),
    );
    repo = GroceryRepository(db);
  });

  tearDown(() => db.close());

  const milk = GroceryItem(name: 'Milk', quantity: 2, category: 'Dairy');

  test('add assigns an id and the item is retrievable', () async {
    final saved = await repo.add(milk);
    expect(saved.id, isNotNull);
    expect(await repo.getAll(), [saved]);
  });

  test('new item is not bought by default', () async {
    final saved = await repo.add(milk);
    expect((await repo.getAll()).single.bought, isFalse);
    expect(saved.bought, isFalse);
  });

  test('setBought marks the item as bought', () async {
    final saved = await repo.add(milk);
    await repo.setBought(saved.id!, true);
    expect((await repo.getAll()).single.bought, isTrue);
  });

  test('delete removes the item', () async {
    final saved = await repo.add(milk);
    await repo.delete(saved.id!);
    expect(await repo.getAll(), isEmpty);
  });

  test('empty name is rejected with EmptyNameException', () async {
    expect(
      () => repo.add(const GroceryItem(name: '   ', quantity: 1, category: 'X')),
      throwsA(isA<EmptyNameException>()),
    );
  });

  test('rejected item is not written to the database', () async {
    try {
      await repo.add(const GroceryItem(name: '', quantity: 1, category: 'X'));
    } catch (_) {}
    expect(await repo.getAll(), isEmpty);
  });
}