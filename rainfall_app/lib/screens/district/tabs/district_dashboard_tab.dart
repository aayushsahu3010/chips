import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/station.dart';
import '../../../providers/station_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../../widgets/metric_card.dart';
import '../../../core/constants/mock_data.dart' as md;

class DistrictDashboardTab extends ConsumerWidget {
  const DistrictDashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationProvider);
    final reported = stations.where((s) => s.status == StationStatus.green).length;
    final missing = stations.where((s) => s.status == StationStatus.red).length;
    final total = stations.length;

    final allSubs = ref.watch(submissionProvider);
    final todaySubs = allSubs.where((s) {
      final today = DateTime.now();
      return s.timestamp.day == today.day &&
             s.timestamp.month == today.month &&
             s.timestamp.year == today.year;
    }).toList();

    final avgRainfall = todaySubs.isEmpty
        ? 0.0
        : todaySubs.fold(0.0, (sum, s) => sum + s.rainfallMm) / todaySubs.length;
    final highestSub = todaySubs.isEmpty
        ? null
        : todaySubs.reduce((a, b) => a.rainfallMm > b.rainfallMm ? a : b);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Raipur District Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8,
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.15,
            children: [
              MetricCard(label: 'Total Stations', value: '$total',
                  icon: Icons.sensors, color: AppColors.primary),
              MetricCard(label: 'Reported Today', value: '$reported',
                  icon: Icons.check_circle_outline, color: AppColors.primaryDark), // Instruction says blue
              MetricCard(label: 'Missing', value: '$missing',
                  icon: Icons.cancel_outlined, color: AppColors.red),
              MetricCard(label: 'Avg Rainfall', value: '${avgRainfall.toStringAsFixed(1)} mm',
                  icon: Icons.water_drop_outlined, color: Colors.teal), // Instruction says teal
            ],
          ),
          const SizedBox(height: 8),
          
          // Highest Rainfall Card
          Card(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.trending_up, color: AppColors.primary, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Highest Rainfall Today', style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        const SizedBox(height: 4),
                        Text(
                          highestSub != null
                              ? '${highestSub.rainfallMm.toStringAsFixed(1)} mm — ${stations.firstWhere((s) => s.id == highestSub.stationId).name} Station'
                              : 'No data today',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          const Text('Block-wise Summary', style: TextStyle(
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
                  children: ['Block', 'Total', 'OK', 'Miss']
                      .map((h) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Text(h, style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 12,
                                color: AppColors.textSecondary)),
                          ))
                      .toList(),
                ),
                ...md.blocks.map((b) {
                  final bStations = stations.where((s) => s.blockId == b.id).toList();
                  final bReported = bStations.where((s) => s.status == StationStatus.green).length;
                  final bMissing  = bStations.where((s) => s.status == StationStatus.red).length;
                  return TableRow(
                    children: [
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Text('${bStations.length}')),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Text('$bReported',
                              style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w700))),
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Text('$bMissing',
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
