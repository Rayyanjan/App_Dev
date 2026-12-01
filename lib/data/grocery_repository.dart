import 'package:sqflite/sqflite.dart';
import 'grocery_item.dart';

class EmptyNameException implements Exception {
  @override
  String toString() => 'Name cannot be empty';
}

class GroceryRepository {
  GroceryRepository(this._db);
  final Database _db;
  static const table = 'items';

  static Future<Database> open(String path) =>
      openDatabase(path, version: 1, onCreate: (db, _) => createSchema(db));

  static Future<void> createSchema(Database db) => db.execute('''
    CREATE TABLE $table(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      category TEXT NOT NULL,
      bought INTEGER NOT NULL DEFAULT 0
    )''');

  Future<GroceryItem> add(GroceryItem item) async {
    if (item.name.trim().isEmpty) throw EmptyNameException();
    final id = await _db.insert(table, item.toMap());
    return item.copyWith(id: id);
  }

  Future<List<GroceryItem>> getAll() async {
    final rows = await _db.query(table, orderBy: 'id');
    return rows.map(GroceryItem.fromMap).toList();
  }

  Future<void> update(GroceryItem item) async {
    if (item.name.trim().isEmpty) throw EmptyNameException();
    await _db.update(table, item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<void> setBought(int id, bool bought) =>
      _db.update(table, {'bought': bought ? 1 : 0}, where: 'id = ?', whereArgs: [id]);

  Future<void> delete(int id) => _db.delete(table, where: 'id = ?', whereArgs: [id]);
}