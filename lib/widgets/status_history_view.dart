import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/parcel_status.dart';
import '../models/status_history.dart';
import '../provider/parcel_provider.dart';
import '../core/formatters.dart';

class StatusHistoryView extends StatefulWidget {
  const StatusHistoryView({super.key, required this.parcelId});

  final String parcelId;

  @override
  State<StatusHistoryView> createState() => _StatusHistoryViewState();
}

class _StatusHistoryViewState extends State<StatusHistoryView> {
  late Stream<List<StatusHistory>> _history = _watch();

  Stream<List<StatusHistory>> _watch() =>
      context.read<ParcelProvider>().watchHistory(widget.parcelId);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _history,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ListTile(
            title: Text('${snapshot.error}'),
            trailing: IconButton(
              tooltip: 'Дахин оролдох',
              icon: const Icon(Icons.refresh),
              onPressed: () => setState(() => _history = _watch()),
            ),
          );
        }
        final history = snapshot.data;
        if (history == null) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (history.isEmpty) {
          return const ListTile(title: Text('Түүх олдсонгүй'));
        }
        final dates = {
          for (final entry in history) entry.status: entry.changedAt,
        };
        return Column(
          children: [
            for (final status in ParcelStatus.values)
              ListTile(
                enabled: dates.containsKey(status),
                leading: Icon(
                  dates.containsKey(status)
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                ),
                title: Text(status.label),
                subtitle: Text(formatDate(dates[status])),
              ),
          ],
        );
      },
    );
  }
}
