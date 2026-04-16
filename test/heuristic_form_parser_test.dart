import 'package:flutter_test/flutter_test.dart';
import 'package:temple_visitor_app/services/heuristic_form_parser.dart';

void main() {
  test('plus 2 maps to other count', () {
    final p = HeuristicFormParser.parseRegistration(
      'Rama Ayodhya plus 2',
    );
    expect(p.other, 2);
    expect(p.name, isNotNull);
  });

  test('with X and N others maps to other count', () {
    final p = HeuristicFormParser.parseRegistration(
      'Rakesh Soni sadulshahar with mehak and 2 others',
    );
    expect(p.other, 3);
  });

  test('Hindi do mahilayen teen purush splits place and counts', () {
    final p = HeuristicFormParser.parseRegistration(
      'Rakesh Soni sadulshahar do mahilayen teen purush',
    );
    expect(p.female, 2);
    expect(p.male, 3);
    expect(p.place, 'sadulshahar');
    expect(p.name, 'Rakesh Soni');
  });

  test('English two ladies three gents', () {
    final p = HeuristicFormParser.parseRegistration(
      'Krishna Vrindavan two ladies three gents',
    );
    expect(p.female, 2);
    expect(p.male, 3);
    // Two-token name heuristic: city stays in name unless a third token starts place.
    expect(p.name, 'Krishna Vrindavan');
    expect(p.place, isNull);
  });

  test('kids/bache go to other', () {
    final p = HeuristicFormParser.parseRegistration(
      'Sita Janakpur four kids',
    );
    expect(p.other, 4);
  });

  test('extracts 10-digit mobile before name/place split', () {
    final p = HeuristicFormParser.parseRegistration(
      'Rama Ayodhya 9876543210',
    );
    expect(p.mobile, '9876543210');
    expect(p.name, 'Rama Ayodhya');
    expect(p.place, isNull);
  });

  test('extracts mobile with 91 prefix verbatim', () {
    final p = HeuristicFormParser.parseRegistration(
      'Krishna Vrindavan Mathura 919876543210',
    );
    expect(p.mobile, '919876543210');
    expect(p.name, 'Krishna Vrindavan');
    expect(p.place, 'Mathura');
  });

  test('11-digit ASR-style mobile verbatim', () {
    final p = HeuristicFormParser.parseRegistration(
      'Rama Ayodhya 96502142215',
    );
    expect(p.mobile, '96502142215');
    expect(p.name, 'Rama Ayodhya');
    expect(p.place, isNull);
  });

  test('spaced digits and mobile keyword go to mobile field not place', () {
    final p = HeuristicFormParser.parseRegistration(
      'Rakesh Soni sadulshahar mobile 9650 214 215',
    );
    expect(p.mobile, '9650214215');
    expect(p.name, 'Rakesh Soni');
    expect(p.place, 'sadulshahar');
  });
}
