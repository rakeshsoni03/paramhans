import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/db_setup.dart';
import '../data/repository_provider.dart';

const _sqliteMagic = 'SQLite format 3';

bool _isSqliteFile(List<int> bytes) {
  if (bytes.length < 16) return false;
  final head = utf8.decode(bytes.sublist(0, _sqliteMagic.length));
  return head == _sqliteMagic;
}

/// Export DB to a temp file and open share sheet. Invalidates [visitorRepositoryProvider] after.
Future<void> exportDatabaseBackup(WidgetRef ref) async {
  if (kIsWeb) return;

  final repo = ref.read(visitorRepositoryProvider);
  await repo.closeDb();
  try {
    final dbPath = await resolvedDatabasePath();
    final src = File(dbPath);
    if (!await src.exists()) {
      throw StateError('Database file missing');
    }
    final tempDir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final outPath = p.join(tempDir.path, 'temple_visitor_backup_$stamp.db');
    await src.copy(outPath);
    await Share.shareXFiles(
      [XFile(outPath)],
      subject: 'Temple visitor backup',
    );
  } finally {
    ref.invalidate(visitorRepositoryProvider);
  }
}

/// Replace local DB with picked file. Invalidates [visitorRepositoryProvider] after.
Future<void> importDatabaseBackup(WidgetRef ref) async {
  if (kIsWeb) return;

  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['db'],
    withData: true,
  );
  if (result == null || result.files.isEmpty) return;

  final file = result.files.single;
  Uint8List? bytes = file.bytes;
  final path = file.path;
  if (bytes == null && path != null) {
    bytes = await File(path).readAsBytes();
  }
  if (bytes == null) return;

  if (!_isSqliteFile(bytes)) {
    throw StateError('Not a valid SQLite database file');
  }

  final repo = ref.read(visitorRepositoryProvider);
  await repo.closeDb();
  try {
    final dbPath = await resolvedDatabasePath();
    final target = File(dbPath);
    if (await target.exists()) {
      await target.delete();
    }
    await target.writeAsBytes(bytes, flush: true);
  } finally {
    ref.invalidate(visitorRepositoryProvider);
  }
}

bool backupSupported() => !kIsWeb;
