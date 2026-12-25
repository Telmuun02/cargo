enum ParcelStatus {
  registered('Бүртгүүлсэн'),
  arrivedWarehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrivedUb('УБ-д ирсэн'),
  delivered('Олгосон');

  const ParcelStatus(this.label);

  final String label;
}
