// lib/screens/operator/offline_queue_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/submission_provider.dart';
import '../../providers/station_provider.dart';

class OfflineQueueScreen extends ConsumerWidget {
  const OfflineQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(submissionProvider).where((s) => !s.isSynced).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final stations = ref.watch(stationProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Offline Queue'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (pending.isNotEmpty)
            TextButton.icon(
              icon: const Icon(Icons.sync, color: Colors.white),
              label: const Text('Sync All', style: TextStyle(color: Colors.white)),
              onPressed: () {
                ref.read(submissionProvider.notifier).syncAll();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All entries synced successfully ✓'),
                    backgroundColor: AppColors.green,
                  ),
                );
              },
            ),
        ],
      ),
      body: pending.isEmpty
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.cloud_done_outlined, size: 72, color: AppColors.green),
                const SizedBox(height: 16),
                const Text('All synced!', style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 6),
                const Text('No pending submissions.',
                    style: TextStyle(color: AppColors.textSecondary)),
              ]),
            )
          : Column(
              children: [
                Container(
                  color: AppColors.yellowBg,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    const Icon(Icons.wifi_off, color: AppColors.yellow, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(
                      '${pending.length} entry(s) waiting to sync',
                      style: const TextStyle(
                          color: AppColors.yellow, fontWeight: FontWeight.w600),
                    )),
                  ]),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: pending.length,
                    itemBuilder: (_, i) {
                      final sub = pending[i];
                      final station = stations.firstWhere((s) => s.id == sub.stationId,
                          orElse: () => stations.first);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.yellowBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.cloud_off, color: AppColors.yellow),
                          ),
                          title: Row(children: [
                            Text('${sub.rainfallMm.toStringAsFixed(1)} mm',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                            const SizedBox(width: 10),
                            Text(station.id, style: const TextStyle(
                                fontSize: 11, color: AppColors.textHint,
                                letterSpacing: 0.5, fontWeight: FontWeight.w500)),
                          ]),
                          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const SizedBox(height: 4),
                            Text(DateFormat('dd MMM yyyy HH:mm').format(sub.timestamp),
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            Text(station.name, style: const TextStyle(fontSize: 12)),
                            if (sub.remarks.isNotEmpty)
                              Text('"${sub.remarks}"',
                                  style: const TextStyle(fontSize: 11,
                                      fontStyle: FontStyle.italic, color: AppColors.textHint)),
                          ]),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.yellowBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.yellow),
                            ),
                            child: const Text('PENDING',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800,
                                    color: AppColors.yellow, letterSpacing: 0.5)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
