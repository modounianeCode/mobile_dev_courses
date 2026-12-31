import 'dart:io';

import 'package:dev_mobile_courses/models/personne.dart';
import 'package:dev_mobile_courses/models/user.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static String? path;
  static final _databaseName = "mydb.db";
  static final _databaseVersion = 1;
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  // only have a single app-wide reference to the database
  static Database? _database;
  Future get database async {
    if (_database != null) return _database;
    // lazily instantiate the db the first time it is accessed
    _database = await _initDatabase();
    return _database;
  }

  _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    // return _database!;
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<bool> isDatabaseExists(String path) async {
    return await databaseExists(path);
  }

  // SQL code to create the database table
  Future _onCreate(Database db, int version) async {
    await db.execute(
      "CREATE TABLE users(id INTEGER PRIMARY KEY, prenom TEXT, nom TEXT,adresse TEXT,telephone TEXT ,sexe TEXT,email TEXT, password TEXT)",
    );
    await db.execute(
      "CREATE TABLE IF NOT EXISTS personne ("
      "id INTEGER PRIMARY KEY AUTOINCREMENT, "
      "nom TEXT, "
      "metier TEXT, "
      "telephone INTEGER, "
      "imageProfil TEXT"
      ")",
    );
  }

  // existing code...
  // Function to upgrade the database
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      await db.execute("PRAGMA user_version = $newVersion");
    }
  }

  // Modify the _initDatabase function to handle database upgrades
  Future insertPersonne(Personne personne) async {
    Database db = await instance.database;
    var personnes = await db.rawQuery(
      "select * from personne where nom = '${personne.nom}'",
    );
    if (personnes.length > 0) {
      return -1;
    }
    return await db.insert(
      "personne",
      personne.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future getAllPersonnes() async {
    Database db = await instance.database;
    var res = await db.rawQuery("select * from personne");
    if (res.length > 0) {
      List personnes = res.toList().map((c) => Personne.fromMap(c)).toList();
      return personnes;
    }
    return -1;
  }

  Future insertUser(User user) async {
    Database db = await instance.database;
    var users = await db.rawQuery(
      "select * from users where email = '${user.email}'",
    );
    if (users.length > 0) {
      return -1;
    }
    return await db.insert(
      "users",
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future checkUserLogin(String email, String password) async {
    Database db = await instance.database;
    var res2 = await db.rawQuery(
      "select * from users where email = '$email' and password = '$password'",
    );
    print(res2.toString());
    if (res2.length > 0) {
      List list = res2.toList().map((c) => User.fromMap(c)).toList();
      return list[0];
    }
    return -1;
  }

  Future checkUserEmail(String email) async {
    Database db = await instance.database;
    var res2 = await db.rawQuery(
      "select * from users where email = '${(email)}'",
    );
    print(res2.toString());
    if (res2.length > 0) {
      List list = res2.toList().map((c) => User.fromMap(c)).toList();
      return list[0];
    }
    return -1;
  }

  Future checkUserLoginTelephone(String telephone, String password) async {
    Database db = await instance.database;
    var res2 = await db.rawQuery(
      "select * from users where telephone = '$telephone' and password ='$password'",
    );
    print(res2.toString());
    if (res2.length > 0) {
      List list = res2.toList().map((c) => User.fromMap(c)).toList();
      return list[0];
    }
    return -1;
  }

  Future checkUserTelephone(String telephone) async {
    Database db = await instance.database;
    var res2 = await db.rawQuery(
      "select * from users where telephone = '$telephone'",
    );
    print(res2.toString());
    if (res2.length > 0) {
      List list = res2.toList().map((c) => User.fromMap(c)).toList();
      return list[0];
    }
    return -1;
  }

  Future getUser(int id) async {
    print("voici " + id.toString());
    Database db = await instance.database;
    var res = await db.rawQuery("select * from users where id='$id'");
    print("result user data $res");
    print("result user data " + res.toString());
    List list = res.toList().map((c) => User.fromMap(c)).toList();
    return list[0];
  }

  Future deletePersonne(int id) async {
    Database db = await instance.database;
    try {
      var res = await db.rawQuery("delete from personne where id='$id'");
    } catch (error) {
      return -1;
    }
  }
}
