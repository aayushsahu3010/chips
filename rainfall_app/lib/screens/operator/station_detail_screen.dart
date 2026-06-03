// lib/screens/operator/station_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/mock_data.dart' as md;
import '../../providers/station_provider.dart';
import '../../providers/submission_provider.dart';
import '../../widgets/status_badge.dart';

class StationDetailScreen extends ConsumerWidget {
  final String stationId;
  const StationDetailScreen({super.key, required this.stationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final station    = ref.watch(stationProvider).firstWhere((s) => s.id == stationId);
    final allSubs    = ref.watch(submissionProvider);
    final subs       = allSubs.where((s) => s.stationId == stationId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final village    = md.villageForStation(stationId);
    final block      = md.blockForId(station.blockId);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Station ${station.id}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined, color: Colors.white),
            onPressed: () => context.push('/map/$stationId'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Station Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(station.id, style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary,
                        letterSpacing: 1, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(station.name, style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  ])),
                  StatusBadge(status: station.status, large: true),
                ]),
                const Divider(height: 24),
                _DetailRow(Icons.location_city_outlined, 'Village', village?.name ?? '—'),
                _DetailRow(Icons.map_outlined, 'Block', '${block?.name ?? "—"} Block'),
                _DetailRow(Icons.domain, 'District', 'Raipur'),
                _DetailRow(Icons.my_location, 'Coordinates',
                    '${station.location.latitude.toStringAsFixed(4)}°N, '
                    '${station.location.longitude.toStringAsFixed(4)}°E'),
                if (station.lastRainfallMm != null)
                  _DetailRow(Icons.water_drop_outlined, 'Last Rainfall',
                      '${station.lastRainfallMm!.toStringAsFixed(1)} mm'),
                if (station.lastSubmissionTime != null)
                  _DetailRow(Icons.access_time, 'Last Submitted',
                      DateFormat('dd MMM HH:mm').format(station.lastSubmissionTime!)),
              ]),
            ),
          ),
          const SizedBox(height: 16),

          // Action row
          Row(children: [
            Expanded(child: ElevatedButton.icon(
              icon: const Icon(Icons.map_outlined),
              label: const Text('Open Map'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
              onPressed: () => context.push('/map/$stationId'),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              icon: const Icon(Icons.upload_outlined),
              label: const Text('Submit Data'),
              onPressed: () => context.push('/rainfall-entry/$stationId'),
            )),
          ]),
          const SizedBox(height: 20),

          // History
          const Text('Submission History', style: TextStyle(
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
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.water_drop, color: AppColors.primary),
                ),
                title: Text('${s.rainfallMm.toStringAsFixed(1)} mm',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(DateFormat('dd MMM yyyy · HH:mm').format(s.timestamp),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  if (s.remarks.isNotEmpty)
                    Text('"${s.remarks}"',
                        style: const TextStyle(fontSize: 11, color: AppColors.textHint,
                            fontStyle: FontStyle.italic)),
                ]),
                trailing: Icon(
                  s.isSynced ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                  color: s.isSynced ? AppColors.green : AppColors.yellow,
                  size: 22,
                ),
              ),
            )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Icon(icon, size: 16, color: AppColors.textHint),
        const SizedBox(width: 10),
        Text('$label  ', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        Expanded(child: Text(value, style: const TextStyle(
            fontWeight: FontWeight.w600, fontSize: 13), textAlign: TextAlign.end)),
      ]),
    );
  }
}
