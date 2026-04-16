import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'db_setup.dart' show resolvedDatabasePath;
import 'models.dart';

class VisitorRepository {
  VisitorRepository();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = await resolvedDatabasePath();
    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE visitors (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            place TEXT NOT NULL,
            mobile TEXT,
            total_visit_count INTEGER NOT NULL DEFAULT 0
          );
        ''');
        await db.execute('''
          CREATE TABLE visits (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            visitor_id INTEGER NOT NULL,
            recorded_at TEXT NOT NULL,
            adult_males INTEGER NOT NULL DEFAULT 0,
            adult_females INTEGER NOT NULL DEFAULT 0,
            other_count INTEGER NOT NULL DEFAULT 0,
            description TEXT,
            FOREIGN KEY (visitor_id) REFERENCES visitors (id)
          );
        ''');
        await db.execute(
          'CREATE INDEX idx_visits_recorded_at ON visits (recorded_at);',
        );
        await db.execute(
          'CREATE INDEX idx_visits_visitor ON visits (visitor_id);',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE visits_new (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              visitor_id INTEGER NOT NULL,
              recorded_at TEXT NOT NULL,
              adult_males INTEGER NOT NULL DEFAULT 0,
              adult_females INTEGER NOT NULL DEFAULT 0,
              other_count INTEGER NOT NULL DEFAULT 0,
              description TEXT,
              FOREIGN KEY (visitor_id) REFERENCES visitors (id)
            );
          ''');
          await db.execute('''
            INSERT INTO visits_new (
              id, visitor_id, recorded_at, adult_males, adult_females,
              other_count, description
            )
            SELECT
              id,
              visitor_id,
              recorded_at,
              adult_males,
              adult_females,
              (COALESCE(child_boys, 0) + COALESCE(child_girls, 0)),
              NULL
            FROM visits;
          ''');
          await db.execute('DROP TABLE visits;');
          await db.execute('ALTER TABLE visits_new RENAME TO visits;');
          await db.execute(
            'CREATE INDEX idx_visits_recorded_at ON visits (recorded_at);',
          );
          await db.execute(
            'CREATE INDEX idx_visits_visitor ON visits (visitor_id);',
          );
        }
      },
    );
    return _db!;
  }

  /// Close the DB handle (e.g. before file copy for backup/restore).
  Future<void> closeDb() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }

  static String _likePattern(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return '';
    final escaped = t.replaceAll('%', '').replaceAll('_', '');
    return '%$escaped%';
  }

  Future<List<Visitor>> searchVisitors(String query) async {
    final db = await database;
    final pattern = _likePattern(query);
    if (pattern.isEmpty) return [];

    final rows = await db.query(
      'visitors',
      where:
          'name LIKE ? OR place LIKE ? OR IFNULL(mobile, \'\') LIKE ?',
      whereArgs: [pattern, pattern, pattern],
      orderBy: 'name COLLATE NOCASE ASC',
      limit: 100,
    );
    return rows.map(Visitor.fromMap).toList();
  }

  Future<Visitor?> getVisitor(int id) async {
    final db = await database;
    final rows = await db.query(
      'visitors',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Visitor.fromMap(rows.first);
  }

  /// sqflite_common_ffi_web does not support db.transaction() — use sequential
  /// inserts instead. Single-user web/mobile context makes this safe.
  Future<int> insertVisitor({
    required String name,
    required String place,
    String? mobile,
    required int adultMales,
    required int adultFemales,
    required int otherCount,
    String? description,
  }) async {
    final db = await database;
    final now = DateTime.now().toUtc();
    final id = await db.insert('visitors', {
      'name': name.trim(),
      'place': place.trim(),
      'mobile': (mobile != null && mobile.trim().isNotEmpty)
          ? mobile.trim()
          : null,
      'total_visit_count': 1,
    });
    await db.insert('visits', {
      'visitor_id': id,
      'recorded_at': now.toIso8601String(),
      'adult_males': adultMales,
      'adult_females': adultFemales,
      'other_count': otherCount,
      'description': (description != null && description.trim().isNotEmpty)
          ? description.trim()
          : null,
    });
    return id;
  }

  Future<void> logVisit({
    required int visitorId,
    required int adultMales,
    required int adultFemales,
    required int otherCount,
    String? description,
  }) async {
    final db = await database;
    final now = DateTime.now().toUtc();
    await db.insert('visits', {
      'visitor_id': visitorId,
      'recorded_at': now.toIso8601String(),
      'adult_males': adultMales,
      'adult_females': adultFemales,
      'other_count': otherCount,
      'description': (description != null && description.trim().isNotEmpty)
          ? description.trim()
          : null,
    });
    await db.rawUpdate(
      'UPDATE visitors SET total_visit_count = total_visit_count + 1 WHERE id = ?',
      [visitorId],
    );
  }

  /// One extra person counted under [otherCount] (quick tap).
  Future<void> incrementQuickVisit(int visitorId) async {
    await logVisit(
      visitorId: visitorId,
      adultMales: 0,
      adultFemales: 0,
      otherCount: 1,
    );
  }

  /// Delete a visitor and all their visit entries.
  Future<void> deleteVisitor(int visitorId) async {
    final db = await database;
    await db.delete('visits', where: 'visitor_id = ?', whereArgs: [visitorId]);
    await db.delete('visitors', where: 'id = ?', whereArgs: [visitorId]);
  }

  @visibleForTesting
  Future<void> closeForTest() async {
    await closeDb();
  }
}

extension VisitorRepositoryReport on VisitorRepository {
  (DateTime start, DateTime end) _dayBoundsLocal(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    final start = d;
    final end = d.add(const Duration(days: 1));
    return (start, end);
  }

  Future<DailyReport> reportForDay(DateTime day) async {
    final db = await database;
    final (start, end) = _dayBoundsLocal(day);
    final startIso = start.toUtc().toIso8601String();
    final endIso = end.toUtc().toIso8601String();

    final visitRows = await db.rawQuery(
      '''
      SELECT v.*, vis.name AS v_name, vis.place AS v_place, vis.mobile AS v_mobile
      FROM visits v
      INNER JOIN visitors vis ON vis.id = v.visitor_id
      WHERE v.recorded_at >= ? AND v.recorded_at < ?
      ORDER BY v.recorded_at ASC
      ''',
      [startIso, endIso],
    );

    var headcount = 0;
    final list = <VisitWithVisitor>[];
    for (final row in visitRows) {
      final visit = Visit.fromMap(row);
      headcount += visit.headcount;
      list.add(
        VisitWithVisitor(
          visit: visit,
          visitorName: row['v_name']! as String,
          visitorPlace: row['v_place']! as String,
          visitorMobile: row['v_mobile'] as String?,
        ),
      );
    }

    return DailyReport(
      day: DateTime(day.year, day.month, day.day),
      totalHeadcount: headcount,
      visitEntryCount: list.length,
      visits: list,
    );
  }
}

class DailyReport {
  const DailyReport({
    required this.day,
    required this.totalHeadcount,
    required this.visitEntryCount,
    required this.visits,
  });

  final DateTime day;
  final int totalHeadcount;
  final int visitEntryCount;
  final List<VisitWithVisitor> visits;
}
