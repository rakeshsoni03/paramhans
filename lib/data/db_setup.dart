import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Call once before opening any database (required for web).
Future<void> setupSqlite() async {
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
}

Future<String> resolvedDatabasePath() async {
  if (kIsWeb) {
    // On web there is no filesystem; sqflite_common_ffi_web stores the DB in
    // IndexedDB keyed by name. getDatabasesPath() is unsupported.
    return 'temple_visitor.db';
  }
  final dir = await getDatabasesPath();
  return p.join(dir, 'temple_visitor.db');
}
