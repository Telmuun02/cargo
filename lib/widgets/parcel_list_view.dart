import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/parcel.dart';
import '../provider/parcel_provider.dart';

class ParcelListView extends StatelessWidget {
  const ParcelListView({
    super.key,
    required this.parcels,
    required this.emptyMessage,
    required this.itemBuilder,
  });

  final List<Parcel> parcels;
  final String emptyMessage;
  final Widget Function(Parcel parcel) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParcelProvider>();
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = provider.error;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(error),
            FilledButton(
              onPressed: provider.load,
              child: const Text('Дахин оролдох'),
            ),
          ],
        ),
      );
    }
    if (parcels.isEmpty) return Center(child: Text(emptyMessage));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: parcels.length,
      itemBuilder: (context, index) => itemBuilder(parcels[index]),
    );
  }
}
