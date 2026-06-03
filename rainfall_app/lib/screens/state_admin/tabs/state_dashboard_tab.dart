import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/station.dart';
import '../../../providers/station_provider.dart';
import '../../../widgets/metric_card.dart';

class StateDashboardTab extends ConsumerWidget {
  const StateDashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationProvider);
    final reported = stations.where((s) => s.status == StationStatus.green).length;
    final missing = stations.where((s) => s.status == StationStatus.red).length;
    final total = stations.length;

    // Greeting logic based on time
    final hour = DateTime.now().hour;
    String greeting = 'Good morning';
    if (hour >= 12 && hour < 17) greeting = 'Good afternoon';
    else if (hour >= 17) greeting = 'Good evening';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Chhattisgarh Overview'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('$greeting, R.K.',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8,
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.15,
            children: [
              const MetricCard(label: 'Total Districts', value: '1', // MVP
                  icon: Icons.map, color: AppColors.primary),
              MetricCard(label: 'Total Stations', value: '$total',
                  icon: Icons.sensors, color: AppColors.primaryDark),
              MetricCard(label: 'Reported Today', value: '$reported',
                  icon: Icons.check_circle_outline, color: AppColors.primary), // blue
              MetricCard(label: 'Missing', value: '$missing',
                  icon: Icons.cancel_outlined, color: AppColors.red),
            ],
          ),
          const SizedBox(height: 24),
          const Text('District-wise Status', style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          
          // MVP District List (Only Raipur is real, others are mock for UI)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.map, color: AppColors.green),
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
                // Future: Navigate into district
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Use District Wise tab to drill down.')),
                );
              },
            ),
          ),
          
          // Mock District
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
                child: const Icon(Icons.map, color: AppColors.red),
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
