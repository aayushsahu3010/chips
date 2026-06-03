import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/station.dart';
import '../../../providers/station_provider.dart';

class StateDistrictTab extends ConsumerWidget {
  const StateDistrictTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationProvider);

    final reported = stations.where((s) => s.status == StationStatus.green).length;
    final missing  = stations.where((s) => s.status == StationStatus.red).length;
    final pending  = stations.where((s) => s.status == StationStatus.yellow).length;
    final total    = stations.length;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('District Wise Status'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Raipur (Mock Data using real MVP stations)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: (missing > 0 ? AppColors.red : AppColors.green).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.domain, color: missing > 0 ? AppColors.red : AppColors.green),
              ),
              title: const Text('Raipur', style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(
                  children: [
                    _StatBadge('$total Total', Colors.grey.shade700),
                    const SizedBox(width: 8),
                    _StatBadge('$reported OK', AppColors.green),
                    const SizedBox(width: 8),
                    if (missing > 0) _StatBadge('$missing Miss', AppColors.red),
                  ],
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Drill down to Raipur District coming soon...')),
                );
              },
            ),
          ),
          // Bilaspur Mock
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.domain, color: AppColors.red),
              ),
              title: const Text('Bilaspur', style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(
                  children: [
                    _StatBadge('8 Total', Colors.grey.shade700),
                    const SizedBox(width: 8),
                    _StatBadge('0 OK', AppColors.green),
                    const SizedBox(width: 8),
                    _StatBadge('8 Miss', AppColors.red),
                  ],
                ),
              ),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
        ],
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
