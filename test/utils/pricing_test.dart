import 'package:cargo/utils/pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('даалгаврын жишээ, тариф 2500₮', () {
    expect(calculatePrice(2.5, tariff: 2500), 6250);
    expect(calculatePrice(1.234, tariff: 2500), 3085);
    expect(calculatePrice(0.5, tariff: 2500), 3000);
  });

  test('миний тариф 3300₮', () {
    expect(tariffPerKg, 3300);
    expect(calculatePrice(2.5), 8250);
    expect(calculatePrice(0.5), 3000);
  });

  test('хагас төгрөгийг дээш дугуйлна', () {
    expect(calculatePrice(1.005), 3317);
  });
}
