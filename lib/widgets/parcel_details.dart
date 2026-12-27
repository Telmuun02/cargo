import 'package:flutter/material.dart';

import '../models/parcel.dart';
import '../core/formatters.dart';
import 'status_history_view.dart';

class ParcelDetails extends StatelessWidget {
  const ParcelDetails({
    super.key,
    required this.parcel,
    this.showOwner = false,
    this.actions = const [],
  });

  final Parcel parcel;
  final bool showOwner;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final rows = {
      'Тайлбар': parcel.description,
      if (showOwner) 'Эзэн': '${parcel.ownerName} · ${parcel.ownerPhone}',
      'Жин': formatWeight(parcel.weightKg),
      'Үнэ': formatPrice(parcel.price),
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final MapEntry(:key, :value) in rows.entries)
          ListTile(title: Text(key), subtitle: Text(value)),
        ...actions,
        const Divider(height: 32),
        Text('Төлөвийн түүх', style: Theme.of(context).textTheme.titleMedium),
        StatusHistoryView(parcelId: parcel.id),
      ],
    );
  }
}
