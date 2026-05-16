import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/utilisateur.dart';
import '../models/contact.dart';
import '../models/geste_profil.dart';
import '../models/alerte.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('alert_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE utilisateur (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        telephone TEXT NOT NULL,
        messageAlerte TEXT NOT NULL,
        surveillanceActive INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE contact (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        telephone TEXT NOT NULL,
        relation TEXT NOT NULL DEFAULT "Famille"
      )
    ''');

    await db.execute('''
      CREATE TABLE geste_profil (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        seuilMin REAL NOT NULL,
        seuilMax REAL NOT NULL,
        axeDetection TEXT NOT NULL,
        fenetreTempsMs INTEGER NOT NULL,
        nbRepetitions INTEGER NOT NULL,
        estEnregistre INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE alerte (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        horodatage TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        statut TEXT NOT NULL,
        contactsNotifies TEXT NOT NULL
      )
    ''');
  }

  // ===== UTILISATEUR =====
  Future<int> insertUtilisateur(Utilisateur u) async {
    final db = await database;
    return await db.insert('utilisateur', u.toMap());
  }

  Future<Utilisateur?> getUtilisateur() async {
    final db = await database;
    final maps = await db.query('utilisateur', limit: 1);
    if (maps.isEmpty) return null;
    return Utilisateur.fromMap(maps.first);
  }

  Future<int> updateUtilisateur(Utilisateur u) async {
    final db = await database;
    return await db.update('utilisateur', u.toMap(),
        where: 'id = ?', whereArgs: [u.id]);
  }

  // ===== CONTACTS =====
  Future<int> insertContact(Contact c) async {
    final db = await database;
    return await db.insert('contact', c.toMap());
  }

  Future<List<Contact>> getContacts() async {
    final db = await database;
    final maps = await db.query('contact');
    return maps.map((m) => Contact.fromMap(m)).toList();
  }

  Future<int> updateContact(Contact c) async {
    final db = await database;
    return await db.update('contact', c.toMap(),
        where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> deleteContact(int id) async {
    final db = await database;
    return await db.delete('contact', where: 'id = ?', whereArgs: [id]);
  }

  // ===== GESTE PROFIL =====
  Future<int> insertGesteProfil(GesteProfil g) async {
    final db = await database;
    await db.delete('geste_profil');
    return await db.insert('geste_profil', g.toMap());
  }

  Future<GesteProfil?> getGesteProfil() async {
    final db = await database;
    final maps = await db.query('geste_profil', limit: 1);
    if (maps.isEmpty) return null;
    return GesteProfil.fromMap(maps.first);
  }

  // ===== ALERTES =====
  Future<int> insertAlerte(Alerte a) async {
    final db = await database;
    return await db.insert('alerte', a.toMap());
  }

  Future<List<Alerte>> getAlertes() async {
    final db = await database;
    final maps = await db.query('alerte', orderBy: 'horodatage DESC');
    return maps.map((m) => Alerte.fromMap(m)).toList();
  }

  Future<int> deleteAlerte(int id) async {
    final db = await database;
    return await db.delete('alerte', where: 'id = ?', whereArgs: [id]);
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
