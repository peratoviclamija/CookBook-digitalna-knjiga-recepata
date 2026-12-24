import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';
import 'seed_data.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'cookbook.db';
  static const int _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE Recepti (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        servings INTEGER NOT NULL,
        prep_time INTEGER NOT NULL,
        instructions TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        image_url TEXT,
        external_id TEXT UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE Sastojci (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipe_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        FOREIGN KEY (recipe_id) REFERENCES Recepti(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE SedmicniPlan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipe_id INTEGER NOT NULL,
        day INTEGER NOT NULL,
        FOREIGN KEY (recipe_id) REFERENCES Recepti(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE ListaKupovine (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        is_bought INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await _seed(db);
  }

  /// Početni lokalni recepti, unose se samo pri prvom kreiranju baze.
  Future<void> _seed(Database db) async {
    for (final recipe in seedRecipes) {
      final id = await db.insert('Recepti', recipe.toMap()..remove('id'));
      for (final ing in recipe.ingredients) {
        await db.insert(
          'Sastojci',
          ing.copyWith(recipeId: id).toMap()..remove('id'),
        );
      }
    }
  }

  // ---------- Recepti ----------

  Future<int> insertRecipe(Recipe recipe) async {
    final db = await database;
    return db.transaction((txn) async {
      final id = await txn.insert('Recepti', recipe.toMap()..remove('id'));
      for (final ing in recipe.ingredients) {
        await txn.insert(
          'Sastojci',
          ing.copyWith(recipeId: id).toMap()..remove('id'),
        );
      }
      return id;
    });
  }

  Future<List<Recipe>> getAllRecipes({bool withIngredients = false}) async {
    final db = await database;
    final rows = await db.query('Recepti', orderBy: 'name COLLATE NOCASE');
    return _rowsToRecipes(db, rows, withIngredients);
  }

  Future<List<Recipe>> getFavoriteRecipes() async {
    final db = await database;
    final rows = await db.query(
      'Recepti',
      where: 'is_favorite = 1',
      orderBy: 'name COLLATE NOCASE',
    );
    return _rowsToRecipes(db, rows, false);
  }

  Future<Recipe?> getRecipeById(int id) async {
    final db = await database;
    return _firstRecipe(db, 'id = ?', [id]);
  }

  Future<Recipe?> getRecipeByExternalId(String externalId) async {
    final db = await database;
    return _firstRecipe(db, 'external_id = ?', [externalId]);
  }

  Future<void> updateRecipe(Recipe recipe) async {
    final db = await database;
    final id = recipe.id!;
    await db.transaction((txn) async {
      await txn.update(
        'Recepti',
        recipe.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.delete('Sastojci', where: 'recipe_id = ?', whereArgs: [id]);
      for (final ing in recipe.ingredients) {
        await txn.insert(
          'Sastojci',
          ing.copyWith(recipeId: id).toMap()..remove('id'),
        );
      }
    });
  }

  Future<void> setFavorite(int id, bool value) async {
    final db = await database;
    await db.update(
      'Recepti',
      {'is_favorite': value ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteRecipe(int id) async {
    final db = await database;
    await db.delete('Recepti', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countRecipes() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM Recepti');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ---------- pomoćne metode ----------

  Future<List<Ingredient>> _getIngredients(Database db, int recipeId) async {
    final rows = await db.query(
      'Sastojci',
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
      orderBy: 'id',
    );
    return rows.map(Ingredient.fromMap).toList();
  }

  Future<List<Recipe>> _rowsToRecipes(
      Database db,
      List<Map<String, Object?>> rows,
      bool withIngredients,
      ) async {
    final recipes = <Recipe>[];
    for (final row in rows) {
      final ingredients = withIngredients
          ? await _getIngredients(db, row['id'] as int)
          : const <Ingredient>[];
      recipes.add(Recipe.fromMap(row, ingredients: ingredients));
    }
    return recipes;
  }

  Future<Recipe?> _firstRecipe(
      Database db,
      String where,
      List<Object?> args,
      ) async {
    final rows = await db.query('Recepti', where: where, whereArgs: args, limit: 1);
    if (rows.isEmpty) return null;
    final id = rows.first['id'] as int;
    return Recipe.fromMap(rows.first, ingredients: await _getIngredients(db, id));
  }
}