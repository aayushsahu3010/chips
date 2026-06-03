import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/station.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/station_provider.dart';
import '../../../core/constants/mock_data.dart' as md;

class BlockVillageTab extends ConsumerWidget {
  const BlockVillageTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null || user.blockId == null) return const SizedBox();

    final block = md.blockForId(user.blockId!);
    final allStations = ref.watch(stationProvider);
    final blockStations = allStations.where((s) => s.blockId == block?.id).toList();
    final villages = md.villagesForBlock(block!.id);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('${block.name} Village Status'),
        automaticallyImplyLeading: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: villages.length,
        itemBuilder: (context, index) {
          final v = villages[index];
          final vStations = blockStations.where((s) => s.villageId == v.id).toList();
          final vReported = vStations.where((s) => s.status == StationStatus.green).length;
          final vMissing  = vStations.where((s) => s.status == StationStatus.red).length;
          final vPending  = vStations.where((s) => s.status == StationStatus.yellow).length;

          // Determine overall status color for village
          Color statusColor = AppColors.green;
          if (vMissing > 0) statusColor = AppColors.red;
          else if (vPending > 0) statusColor = AppColors.yellow;
          
          if (vStations.isEmpty) statusColor = Colors.grey;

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
                child: Icon(Icons.holiday_village, color: statusColor),
              ),
              title: Text(v.name, style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(
                  children: [
                    _StatBadge('${vStations.length} Total', Colors.grey.shade700),
                    const SizedBox(width: 8),
                    _StatBadge('$vReported OK', AppColors.green),
                    const SizedBox(width: 8),
                    if (vMissing > 0) _StatBadge('$vMissing Miss', AppColors.red),
                  ],
                ),
              ),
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
