import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/parcel.dart';
import '../core/router.dart';
import '../provider/parcel_provider.dart';
import '../core/formatters.dart';
import '../core/parcel_queries.dart';
import '../core/status_rules.dart';
import '../widgets/logout_button.dart';
import '../widgets/feedback.dart';
import '../widgets/parcel_card.dart';
import '../widgets/parcel_list_view.dart';

class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  Future<void> _delete(BuildContext context, Parcel parcel) async {
    final provider = context.read<ParcelProvider>();
    final confirmed = await confirmAction(
      context,
      title: 'Ачаа устгах',
      message: '${parcel.trackCode} ачааг устгах уу?',
      actionLabel: 'Устгах',
    );
    if (!confirmed || !context.mounted) return;
    await runWithMessage(
      context,
      () => provider.delete(parcel),
      success: 'Ачаа устгагдлаа',
    );
  }

  @override
  Widget build(BuildContext context) {
    final parcels = context.watch<ParcelProvider>().parcels;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Миний ачаа'),
        actions: const [LogoutButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go(Routes.addParcel),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: Column(
        children: [
          Card.filled(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              title: const Text('Нийт төлбөр'),
              subtitle: const Text('Олгогдоогүй ачаанууд'),
              trailing: Text(
                formatPrice(totalDue(parcels)),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          Expanded(
            child: ParcelListView(
              parcels: parcels,
              emptyMessage: 'Ачаа бүртгүүлээгүй байна',
              itemBuilder: (parcel) => ParcelCard(
                parcel: parcel,
                onTap: () => context.go(Routes.userParcel(parcel.id)),
                trailing: canEditOrDelete(parcel.status)
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Засах',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () =>
                                context.go(Routes.editParcel(parcel.id)),
                          ),
                          IconButton(
                            tooltip: 'Устгах',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(context, parcel),
                          ),
                        ],
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
