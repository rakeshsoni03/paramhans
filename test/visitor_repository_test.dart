import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:temple_visitor_app/data/visitor_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final path = p.join(await getDatabasesPath(), 'temple_visitor.db');
    await databaseFactory.deleteDatabase(path);
  });

  test('insertVisitor creates visitor and first visit', () async {
    final repo = VisitorRepository();
    final id = await repo.insertVisitor(
      name: 'Rama',
      place: 'Ayodhya',
      mobile: '999',
      adultMales: 1,
      adultFemales: 1,
      childBoys: 0,
      childGirls: 0,
    );
    expect(id, greaterThan(0));

    final v = await repo.getVisitor(id);
    expect(v, isNotNull);
    expect(v!.name, 'Rama');
    expect(v.place, 'Ayodhya');
    expect(v.mobile, '999');
    expect(v.totalVisitCount, 1);

    await repo.closeForTest();
  });

  test('searchVisitors finds by name, place, mobile', () async {
    final repo = VisitorRepository();
    await repo.insertVisitor(
      name: 'Krishna',
      place: 'Vrindavan',
      mobile: '12345',
      adultMales: 2,
      adultFemales: 0,
      childBoys: 0,
      childGirls: 0,
    );

    final byName = await repo.searchVisitors('Kris');
    expect(byName.length, 1);
    expect(byName.first.name, 'Krishna');

    final byPlace = await repo.searchVisitors('Vrin');
    expect(byPlace.length, 1);

    final byMobile = await repo.searchVisitors('234');
    expect(byMobile.length, 1);

    await repo.closeForTest();
  });

  test('reportForDay aggregates headcount and rows', () async {
    final repo = VisitorRepository();
    final id = await repo.insertVisitor(
      name: 'Sita',
      place: 'Janakpur',
      mobile: null,
      adultMales: 1,
      adultFemales: 1,
      childBoys: 1,
      childGirls: 1,
    );
    await repo.logVisit(
      visitorId: id,
      adultMales: 0,
      adultFemales: 0,
      childBoys: 0,
      childGirls: 1,
    );

    final today = DateTime.now();
    final report = await repo.reportForDay(
      DateTime(today.year, today.month, today.day),
    );
    expect(report.visitEntryCount, 2);
    expect(report.totalHeadcount, 4 + 1);

    await repo.closeForTest();
  });
}
