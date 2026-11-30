
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class BaseDeDonnees {
  static Database? _database;

  static Future<void> _creerTableAdministrateurs(
    Database db,
  ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS administrateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        telephone TEXT,
        email TEXT,
        role TEXT NOT NULL,
        actif INTEGER DEFAULT 1
      )
    ''');
  }

  static Future<Database> get database async {
    if (_database != null) return _database!;

    final chemin = join(
      await getDatabasesPath(),
      'educlasse.db',
    );

    _database = await openDatabase(
      chemin,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE eleves (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            matricule TEXT NOT NULL UNIQUE,
            nom TEXT NOT NULL,
            prenom TEXT NOT NULL,
            classe TEXT NOT NULL,
            telephoneParent TEXT,
            sexe TEXT DEFAULT 'Non renseigné',
            synchronise INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE classes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL UNIQUE,
            niveau TEXT,
            synchronise INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            matriculeEleve TEXT NOT NULL,
            matiere TEXT NOT NULL,
            valeur REAL NOT NULL,
            trimestre TEXT NOT NULL,
            bareme INTEGER DEFAULT 20,
            evaluation TEXT DEFAULT 'Évaluation classique',
            synchronise INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE presences (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            matriculeEleve TEXT NOT NULL,
            date TEXT NOT NULL,
            present INTEGER NOT NULL,
            synchronise INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE absences (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            matriculeEleve TEXT NOT NULL,
            date TEXT NOT NULL,
            motif TEXT,
            justifiee INTEGER DEFAULT 0,
            synchronise INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE enseignants (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            prenom TEXT NOT NULL,
            telephone TEXT,
            matieres TEXT,
            classes TEXT,
            synchronise INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE annonces (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titre TEXT NOT NULL,
            message TEXT NOT NULL,
            date TEXT NOT NULL,
            synchronise INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE appels_parents (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            matriculeEleve TEXT NOT NULL,
            telephone TEXT,
            motif TEXT NOT NULL,
            compteRendu TEXT,
            date TEXT NOT NULL,
            synchronise INTEGER DEFAULT 0
          )
        ''');

        await _creerTableAdministrateurs(db);
      },
      onUpgrade: (db, ancienneVersion, nouvelleVersion) async {
        if (ancienneVersion < 2) {
          await _creerTableAdministrateurs(db);
        }
      },
    );

    return _database!;
  }

  static Future<int> ajouterEleve(
    Map<String, dynamic> eleve,
  ) async {
    final db = await database;
    return db.insert(
      'eleves',
      eleve,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  static Future<List<Map<String, dynamic>>> lireEleves() async {
    final db = await database;
    return db.query('eleves', orderBy: 'nom ASC');
  }

  static Future<int> supprimerEleve(int id) async {
    final db = await database;
    return db.delete(
      'eleves',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> ajouterNote(
    Map<String, dynamic> note,
  ) async {
    final db = await database;
    return db.insert('notes', note);
  }

  static Future<List<Map<String, dynamic>>> lireNotes(
    String matricule,
  ) async {
    final db = await database;
    return db.query(
      'notes',
      where: 'matriculeEleve = ?',
      whereArgs: [matricule],
    );
  }

  static Future<int> ajouterPresence(
    Map<String, dynamic> presence,
  ) async {
    final db = await database;
    return db.insert('presences', presence);
  }

  static Future<int> ajouterAbsence(
    Map<String, dynamic> absence,
  ) async {
    final db = await database;
    return db.insert('absences', absence);
  }
}
