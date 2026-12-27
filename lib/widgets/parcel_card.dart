import 'package:flutter/material.dart';

import '../models/parcel.dart';
import '../core/formatters.dart';

class ParcelCard extends StatelessWidget {
  const ParcelCard({
    super.key,
    required this.parcel,
    this.showOwner = false,
    this.trailing,
    this.onTap,
  });

  final Parcel parcel;
  final bool showOwner;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        title: Text(parcel.trackCode),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(parcel.description),
            if (showOwner) Text('${parcel.ownerName} · ${parcel.ownerPhone}'),
            Text(
              '${parcel.status.label} · ${formatPrice(parcel.price)}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        trailing: trailing,
      ),
    );
  }
}
