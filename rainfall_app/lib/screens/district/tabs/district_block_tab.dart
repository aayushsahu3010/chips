import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/station.dart';
import '../../../providers/station_provider.dart';
import '../../../core/constants/mock_data.dart' as md;

class DistrictBlockTab extends ConsumerWidget {
  const DistrictBlockTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Raipur District Blocks'),
        automaticallyImplyLeading: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: md.blocks.length,
        itemBuilder: (context, index) {
          final b = md.blocks[index];
          final bStations = stations.where((s) => s.blockId == b.id).toList();
          final bReported = bStations.where((s) => s.status == StationStatus.green).length;
          final bMissing  = bStations.where((s) => s.status == StationStatus.red).length;
          final bPending  = bStations.where((s) => s.status == StationStatus.yellow).length;

          Color statusColor = AppColors.green;
          if (bMissing > 0) statusColor = AppColors.red;
          else if (bPending > 0) statusColor = AppColors.yellow;
          if (bStations.isEmpty) statusColor = Colors.grey;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.domain, color: statusColor),
              ),
              title: Text(b.name, style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(
                  children: [
                    _StatBadge('${bStations.length} Total', Colors.grey.shade700),
                    const SizedBox(width: 8),
                    _StatBadge('$bReported OK', AppColors.green),
                    const SizedBox(width: 8),
                    if (bMissing > 0) _StatBadge('$bMissing Miss', AppColors.red),
                  ],
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Drill down to ${b.name} Block coming soon...')),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatBadge(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(6),
        color: color.withValues(alpha: 0.05),
      ),
      child: Text(label, style: TextStyle(
          fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
