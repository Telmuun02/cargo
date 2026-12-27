const int studentLastDigit = 8;
const int tariffPerKg = 2500 + 100 * studentLastDigit;
const int minPrice = 3000;

// Жинг тарифаар үржүүлж үнэ бодно. 3000₮-өөс бага гарвал 3000₮ болгоно
// Жинг эхлээд грамм болгодог нь бутархай тооны алдаанаас сэргийлнэ
int calculatePrice(double weightKg, {int tariff = tariffPerKg}) {
  final grams = (weightKg * 1000).round();
  final price = (grams * tariff / 1000).round();
  return price < minPrice ? minPrice : price;
}
