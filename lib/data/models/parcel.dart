import 'parcel_status.dart';

class Parcel {
  const Parcel({
    required this.id,
    required this.trackCode,
    required this.description,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    required this.createdAt,
    this.status = ParcelStatus.registered,
    this.weightKg,
    this.price,
  });

  final String id;
  final String trackCode;
  final String description;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final DateTime createdAt;
  final ParcelStatus status;
  final double? weightKg;
  final int? price;

  Map<String, dynamic> toMap() => {
    'trackCode': trackCode,
    'description': description,
    'ownerId': ownerId,
    'ownerName': ownerName,
    'ownerPhone': ownerPhone,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'status': status.name,
    'weightKg': weightKg,
    'price': price,
  };

  factory Parcel.fromMap(String id, Map<String, dynamic> map) => Parcel(
    id: id,
    trackCode: map['trackCode'] as String,
    description: map['description'] as String,
    ownerId: map['ownerId'] as String,
    ownerName: map['ownerName'] as String,
    ownerPhone: map['ownerPhone'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    status: ParcelStatus.values.byName(map['status'] as String),
    weightKg: (map['weightKg'] as num?)?.toDouble(),
    price: map['price'] as int?,
  );
}
