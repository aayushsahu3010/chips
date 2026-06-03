import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/station.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/station_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../../widgets/status_badge.dart';
import '../../../core/constants/mock_data.dart' as md;

class OperatorHomeTab extends ConsumerWidget {
  const OperatorHomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null || user.stationId == null) return const SizedBox();

    final station = ref.watch(stationProvider).firstWhere(
          (s) => s.id == user.stationId,
          orElse: () => md.buildStations().first,
        );

    final subs = ref.watch(submissionProvider)
        .where((s) => s.stationId == user.stationId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Raipur Rainfall Monitoring'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Welcome, ${user.displayName.split('–').first.trim()}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          _buildStationCard(station),
          const SizedBox(height: 24),
          const Text('Recent Submissions', style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 10),
          if (subs.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(24),
              child: Center(child: Text('No submissions yet.',
                  style: TextStyle(color: AppColors.textHint)))))
          else
            ...subs.map((s) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.water_drop, color: AppColors.primary),
                ),
                title: Text('${s.rainfallMm.toStringAsFixed(1)} mm',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(DateFormat('dd MMM yyyy · HH:mm').format(s.timestamp),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  if (s.remarks.isNotEmpty)
                    Text('"${s.remarks}"',
                        style: const TextStyle(fontSize: 11, color: AppColors.textHint, fontStyle: FontStyle.italic)),
                ]),
                trailing: Icon(
                  s.isSynced ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                  color: s.isSynced ? AppColors.green : AppColors.yellow,
                  size: 22,
                ),
              ),
            )),
        ],
      ),
    );
  }

  Widget _buildStationCard(RainfallStation station) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(station.id, style: const TextStyle(
                        color: AppColors.textHint, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 1)),
                    Text(station.name, style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                  ],
                ),
                StatusBadge(status: station.status, large: true),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today's Reading", style: TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
                    Text(
                      station.lastRainfallMm != null ? '${station.lastRainfallMm!.toStringAsFixed(1)} mm' : '—',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.accent),
                    ),
                  ],
                ),
                if (station.lastSubmissionTime != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("Time", style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                      Text(
                        DateFormat('HH:mm').format(station.lastSubmissionTime!),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
