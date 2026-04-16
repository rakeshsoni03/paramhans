import 'package:flutter_test/flutter_test.dart';
import 'package:temple_visitor_app/utils/indian_mobile.dart';

void main() {
  test('empty optional valid', () {
    expect(IndianMobile.isValidOptional(null), true);
    expect(IndianMobile.isValidOptional(''), true);
    expect(IndianMobile.isValidOptional('  '), true);
    expect(IndianMobile.isValidOptionalLoose(null), true);
    expect(IndianMobile.isValidOptionalLoose(''), true);
  });

  test('valid 10-digit and 91 prefix', () {
    expect(IndianMobile.isValidOptional('9876543210'), true);
    expect(IndianMobile.normalizeDigits('9876543210'), '9876543210');
    expect(IndianMobile.normalizeDigits('919876543210'), '9876543210');
    expect(IndianMobile.storageDigits('919876543210'), '9876543210');
    expect(IndianMobile.storageForRegistration('919876543210'), '9876543210');
  });

  test('loose accepts 11-digit ASR', () {
    expect(IndianMobile.isValidOptionalLoose('96502142215'), true);
    expect(IndianMobile.storageForRegistration('96502142215'), '96502142215');
    expect(IndianMobile.looksLikeIndianMobileDigits('96502142215'), true);
  });

  test('invalid rejected', () {
    expect(IndianMobile.isValidOptional('1234567890'), false);
    expect(IndianMobile.isValidOptionalLoose('1234567890'), false);
    expect(IndianMobile.isValidOptional('987654321'), false);
    expect(IndianMobile.isValidOptionalLoose('987654321'), false);
    expect(IndianMobile.storageDigits('123'), null);
    expect(IndianMobile.storageForRegistration('123'), null);
  });
}
