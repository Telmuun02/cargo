import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/parcel.dart';
import '../models/parcel_status.dart';
import '../provider/parcel_provider.dart';
import '../core/formatters.dart';
import '../core/status_rules.dart';
import '../widgets/feedback.dart';
import '../widgets/weight_form.dart';

class AdminParcelScreen extends StatelessWidget {
  const AdminParcelScreen({super.key, required this.parcelId});

  final String parcelId;

  Future<void> _advance(
    BuildContext context,
    Parcel parcel,
    ParcelStatus next,
  ) async {
    final provider = context.read<ParcelProvider>();
    final confirmed = await confirmAction(
      context,
      title: 'Төлөв урагшлуулах',
      message: '«${next.label}» болгох уу? Буцаах боломжгүй.',
      actionLabel: 'Урагшлуулах',
    );
    if (!confirmed || !context.mounted) return;
    await runWithMessage(
      context,
      () => provider.changeStatus(parcel, next),
      success: 'Төлөв «${next.label}» боллоо',
    );
  }

  @override
  Widget build(BuildContext context) {
    final parcel = context.watch<ParcelProvider>().findById(parcelId);
    return Scaffold(
      appBar: AppBar(title: Text(parcelId)),
      body: parcel == null
          ? const Center(child: Text('Ачаа олдсонгүй'))
          : _buildDetails(context, parcel),
    );
  }

  Widget _buildDetails(BuildContext context, Parcel parcel) {
    final next = nextStatus(parcel.status);
    final blockedReason = next == null
        ? null
        : checkTransition(parcel.status, next, weightKg: parcel.weightKg);
    final rows = {
      'Тайлбар': parcel.description,
      'Эзэн': parcel.ownerName,
      'Утас': parcel.ownerPhone,
      'Төлөв': parcel.status.label,
      'Жин': formatWeight(parcel.weightKg),
      'Үнэ': formatPrice(parcel.price),
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final MapEntry(:key, :value) in rows.entries)
          ListTile(title: Text(key), subtitle: Text(value)),
        if (canSetWeight(parcel.status)) ...[
          const Divider(),
          WeightForm(parcel: parcel),
        ],
        if (next != null) ...[
          const SizedBox(height: 16),
          if (blockedReason != null)
            Text(blockedReason, textAlign: TextAlign.center),
          OutlinedButton(
            onPressed: blockedReason == null
                ? () => _advance(context, parcel, next)
                : null,
            child: Text('«${next.label}» болгох'),
          ),
        ],
      ],
    );
  }
}
