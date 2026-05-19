// lib/services/database_service.dart
//
// SQLite local database — no internet / no API needed.
// Stores the entire resume (personal info, education, experience,
// projects, skills) in a single JSON column for simplicity.

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart';
import '../models/resume_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _db;

  // ── Open / Create DB ───────────────────────────────────────────
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    // Platform-specific factory setup
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    } else if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = kIsWeb ? 'resume_builder.db' : join(await getDatabasesPath(), 'resume_builder.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE resume (
            id       TEXT PRIMARY KEY,
            user_id  TEXT NOT NULL,
            data     TEXT NOT NULL,
            updated  TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // ── Save Resume ────────────────────────────────────────────────
  Future<void> saveResume(ResumeModel resume, {String userId = 'local_user'}) async {
    final db = await database;
    await db.insert(
      'resume',
      {
        'id': resume.id,
        'user_id': userId,
        'data': jsonEncode(resume.toMap()),
        'updated': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ── Load Resume ────────────────────────────────────────────────
  Future<ResumeModel?> loadResume({String userId = 'local_user'}) async {
    final db = await database;
    final rows = await db.query(
      'resume',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'updated DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final map = jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
    return ResumeModel.fromMap(map);
  }

  // ── Delete All ─────────────────────────────────────────────────
  Future<void> clearResume({String userId = 'local_user'}) async {
    final db = await database;
    await db.delete('resume', where: 'user_id = ?', whereArgs: [userId]);
  }
}
