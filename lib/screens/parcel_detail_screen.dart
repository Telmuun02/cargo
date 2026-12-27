import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/parcel_provider.dart';
import '../widgets/parcel_details.dart';

class ParcelDetailScreen extends StatelessWidget {
  const ParcelDetailScreen({super.key, required this.parcelId});

  final String parcelId;

  @override
  Widget build(BuildContext context) {
    final parcel = context.watch<ParcelProvider>().findById(parcelId);
    return Scaffold(
      appBar: AppBar(title: Text(parcelId)),
      body: parcel == null
          ? const Center(child: Text('Ачаа олдсонгүй'))
          : ParcelDetails(parcel: parcel),
    );
  }
}
