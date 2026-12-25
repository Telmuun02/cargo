import 'parcel_status.dart';

class StatusHistory {
  const StatusHistory({
    required this.id,
    required this.parcelId,
    required this.status,
    required this.changedAt,
  });

  final String id;
  final String parcelId;
  final ParcelStatus status;
  final DateTime changedAt;

  Map<String, dynamic> toMap() => {
    'parcelId': parcelId,
    'status': status.name,
    'changedAt': changedAt.millisecondsSinceEpoch,
  };

  factory StatusHistory.fromMap(String id, Map<String, dynamic> map) =>
      StatusHistory(
        id: id,
        parcelId: map['parcelId'] as String,
        status: ParcelStatus.values.byName(map['status'] as String),
        changedAt: DateTime.fromMillisecondsSinceEpoch(map['changedAt'] as int),
      );
}
