const int studentLastDigit = 8;
const int tariffPerKg = 2500 + 100 * studentLastDigit;
const int minPrice = 3000;

int calculatePrice(double weightKg, {int tariff = tariffPerKg}) {
  final grams = (weightKg * 1000).round();
  final price = (grams * tariff / 1000).round();
  return price < minPrice ? minPrice : price;
}
