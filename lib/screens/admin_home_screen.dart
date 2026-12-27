import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/parcel_status.dart';
import '../core/router.dart';
import '../provider/parcel_provider.dart';
import '../core/parcel_queries.dart';
import '../widgets/logout_button.dart';
import '../widgets/parcel_card.dart';
import '../widgets/parcel_list_view.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  String _query = '';
  ParcelStatus? _status;

  @override
  Widget build(BuildContext context) {
    final parcels = context.watch<ParcelProvider>().parcels;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүх ачаа'),
        actions: const [LogoutButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Трак код эсвэл утас',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text('Бүгд (${parcels.length})'),
                  selected: _status == null,
                  onSelected: (_) => setState(() => _status = null),
                ),
                for (final status in ParcelStatus.values)
                  ChoiceChip(
                    label: Text(
                      '${status.label} (${countWithStatus(parcels, status)})',
                    ),
                    selected: _status == status,
                    onSelected: (_) => setState(() => _status = status),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ParcelListView(
              parcels: filterParcels(parcels, query: _query, status: _status),
              emptyMessage: 'Ачаа олдсонгүй',
              itemBuilder: (parcel) => ParcelCard(
                parcel: parcel,
                showOwner: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(Routes.adminParcel(parcel.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
