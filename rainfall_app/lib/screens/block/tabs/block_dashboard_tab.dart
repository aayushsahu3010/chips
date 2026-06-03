import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/station.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/station_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../../widgets/metric_card.dart';
import '../../../core/constants/mock_data.dart' as md;

class BlockDashboardTab extends ConsumerWidget {
  const BlockDashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null || user.blockId == null) return const SizedBox();

    final block = md.blockForId(user.blockId!);
    final allStations = ref.watch(stationProvider);
    final blockStations = allStations.where((s) => s.blockId == block?.id).toList();
    
    final reported = blockStations.where((s) => s.status == StationStatus.green).length;
    final missing = blockStations.where((s) => s.status == StationStatus.red).length;
    final pending = blockStations.where((s) => s.status == StationStatus.yellow).length;
    final total = blockStations.length;

    final allSubs = ref.watch(submissionProvider);
    final todaySubs = allSubs.where((s) {
      final today = DateTime.now();
      return s.timestamp.day == today.day &&
             s.timestamp.month == today.month &&
             s.timestamp.year == today.year &&
             blockStations.any((st) => st.id == s.stationId);
    }).toList();

    final avgRainfall = todaySubs.isEmpty
        ? 0.0
        : todaySubs.fold(0.0, (sum, s) => sum + s.rainfallMm) / todaySubs.length;

    // Build block-level table data (Villages)
    final villages = md.villagesForBlock(block!.id);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('${block.name} Block Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8,
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.8,
            children: [
              MetricCard(label: 'Total Stations', value: '$total',
                  icon: Icons.sensors, color: AppColors.primary),
              MetricCard(label: 'Avg Rainfall', value: '${avgRainfall.toStringAsFixed(1)} mm',
                  icon: Icons.water_drop_outlined, color: AppColors.accent),
              MetricCard(label: 'Reported Today', value: '$reported',
                  icon: Icons.check_circle_outline, color: AppColors.green),
              MetricCard(label: 'Missing', value: '$missing',
                  icon: Icons.cancel_outlined, color: AppColors.red),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Village Summary', style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Card(
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.07)),
                  children: ['Village', 'Total', 'OK', 'Miss']
                      .map((h) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Text(h, style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 12,
                                color: AppColors.textSecondary)),
                          ))
                      .toList(),
                ),
                ...villages.map((v) {
                  final vStations = blockStations.where((s) => s.villageId == v.id).toList();
                  final vReported = vStations.where((s) => s.status == StationStatus.green).length;
                  final vMissing  = vStations.where((s) => s.status == StationStatus.red).length;
                  return TableRow(
                    children: [
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Text(v.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Text('${vStations.length}')),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Text('$vReported',
                              style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w700))),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Text('$vMissing',
                              style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w700))),
                    ],
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
