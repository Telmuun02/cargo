import 'package:cargo/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('утас', () {
    expect(validatePhone('99112233'), isNull);
    expect(validatePhone('60000000'), isNull);
    for (final bad in [
      null,
      '',
      '59112233',
      '9911223',
      '991122334',
      '9911a233',
    ]) {
      expect(validatePhone(bad), isNotNull, reason: '$bad');
    }
  });

  test('нууц үг', () {
    expect(validatePassword('123456'), isNull);
    expect(validatePassword('12345'), isNotNull);
    expect(validatePassword(null), isNotNull);
  });

  test('трак код', () {
    expect(validateTrackCode('abcd1234'), isNull);
    expect(validateTrackCode('A' * 20), isNull);
    for (final bad in [null, 'ABC1234', 'A' * 21, 'ABCD-1234', 'АБВГ1234']) {
      expect(validateTrackCode(bad), isNotNull, reason: '$bad');
    }
    expect(normalizeTrackCode(' abcd1234 '), 'ABCD1234');
  });

  test('жин', () {
    expect(validateWeight('2.5'), isNull);
    expect(validateWeight('2,5'), isNull);
    expect(validateWeight('1000'), isNull);
    for (final bad in [null, '', 'abc', '0', '-1', '1000.1', 'NaN']) {
      expect(validateWeight(bad), isNotNull, reason: '$bad');
    }
  });

  test('заавал бөглөх талбар', () {
    expect(validateRequired('Бат', 'Нэр'), isNull);
    expect(validateRequired('  ', 'Нэр'), 'Нэр оруулна уу');
  });
}
