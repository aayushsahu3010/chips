// lib/screens/state_admin/state_gis_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_colors.dart';
import '../../models/station.dart';
import '../../providers/station_provider.dart';
import '../../providers/submission_provider.dart';
import '../../widgets/metric_card.dart';

// State-level mock: one district in MVP, but shows architecture for expansion
class _DistrictSummary {
  final String name;
  final LatLng center;
  final int total;
  final int reported;
  final int missing;
  final int pending;
  const _DistrictSummary({
    required this.name, required this.center,
    required this.total, required this.reported,
    required this.missing, required this.pending,
  });
}

class StateGisScreen extends ConsumerWidget {
  const StateGisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationProvider);
    final allSubs  = ref.watch(submissionProvider);

    final reported = stations.where((s) => s.status == StationStatus.green).length;
    final missing  = stations.where((s) => s.status == StationStatus.red).length;
    final pending  = stations.where((s) => s.status == StationStatus.yellow).length;
    final total    = stations.length;
    final compliance = total > 0 ? (reported / total * 100).toStringAsFixed(0) : '0';

    final todaySubs = allSubs.where((s) {
      final today = DateTime.now();
      return s.timestamp.day == today.day &&
             s.timestamp.month == today.month &&
             s.timestamp.year == today.year;
    }).toList();
    final avgRainfall = todaySubs.isEmpty
        ? 0.0
        : todaySubs.fold(0.0, (sum, s) => sum + s.rainfallMm) / todaySubs.length;

    // Mock district summaries for state view (Raipur + 2 simulated)
    final districtSummaries = [
      _DistrictSummary(
        name: 'Raipur', center: const LatLng(21.25, 81.63),
        total: total, reported: reported, missing: missing, pending: pending,
      ),
      _DistrictSummary(
        name: 'Bilaspur', center: const LatLng(22.09, 82.13),
        total: 8, reported: 8, missing: 0, pending: 0,
      ),
      _DistrictSummary(
        name: 'Durg', center: const LatLng(21.19, 81.28),
        total: 6, reported: 3, missing: 2, pending: 1,
      ),
      _DistrictSummary(
        name: 'Rajnandgaon', center: const LatLng(21.09, 81.03),
        total: 7, reported: 2, missing: 5, pending: 0,
      ),
      _DistrictSummary(
        name: 'Jagdalpur', center: const LatLng(19.08, 82.02),
        total: 9, reported: 7, missing: 1, pending: 1,
      ),
    ];

    Color districtColor(_DistrictSummary d) {
      final rate = d.total > 0 ? d.reported / d.total : 0.0;
      if (rate >= 0.9) return AppColors.green;
      if (rate >= 0.5) return AppColors.yellow;
      return AppColors.red;
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Chhattisgarh State Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: Column(
        children: [
          // State GIS Map
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.38,
            child: Stack(
              children: [
                FlutterMap(
                  options: const MapOptions(
                    initialCenter: LatLng(21.5, 82.0),
                    initialZoom: 6.5,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.cgwrd.rainfall_app',
                    ),
                    MarkerLayer(
                      markers: districtSummaries.map((d) {
                        final color = districtColor(d);
                        return Marker(
                          point: d.center,
                          width: 90,
                          height: 60,
                          child: GestureDetector(
                            onTap: () {
                              if (d.name == 'Raipur') context.push('/district-gis');
                              else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(
                                      '${d.name}: Future module (currently MVP scope = Raipur only)')));
                              }
                            },
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [BoxShadow(
                                      color: color.withOpacity(0.5),
                                      blurRadius: 8, offset: const Offset(0, 3))],
                                ),
                                child: Column(mainAxisSize: MainAxisSize.min, children: [
                                  Text(d.name, style: const TextStyle(
                                      color: Colors.white, fontSize: 9,
                                      fontWeight: FontWeight.w800)),
                                  Text('${d.reported}/${d.total}', style: const TextStyle(
                                      color: Colors.white, fontSize: 8)),
                                ]),
                              ),
                              Icon(Icons.arrow_drop_down, color: color, size: 18),
                            ]),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                Positioned(top: 12, right: 12, child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.93),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)],
                  ),
                  child: const Column(mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    _LegendRow(AppColors.green, '≥ 90% Reported'),
                    SizedBox(height: 5),
                    _LegendRow(AppColors.yellow, '50–89% Partial'),
                    SizedBox(height: 5),
                    _LegendRow(AppColors.red, '< 50% Missing'),
                  ]),
                )),
              ],
            ),
          ),

          // Metrics + Table
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                // Compliance chip
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      'State Reporting Rate: $compliance% (Raipur MVP)',
                      style: const TextStyle(color: Colors.white,
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8,
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.0,
                  children: [
                    MetricCard(label: 'Total Stations (MVP)', value: '$total',
                        icon: Icons.sensors, color: AppColors.primary),
                    MetricCard(label: 'State Avg Rainfall', value: '${avgRainfall.toStringAsFixed(1)} mm',
                        icon: Icons.water_drop_outlined, color: AppColors.accent),
                    MetricCard(label: 'Reported', value: '$reported',
                        icon: Icons.check_circle_outline, color: AppColors.green),
                    MetricCard(label: 'Missing', value: '$missing',
                        icon: Icons.error_outline, color: AppColors.red),
                  ],
                ),
                const SizedBox(height: 14),

                // District table
                const Text('District Comparison', style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: districtSummaries.map((d) {
                      final color = districtColor(d);
                      final rate = d.total > 0 ? d.reported / d.total : 0.0;
                      return ListTile(
                        dense: true,
                        leading: Container(width: 12, height: 12,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                        title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${d.reported}/${d.total} stations reported',
                            style: const TextStyle(fontSize: 11)),
                        trailing: Column(mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                          Text('${(rate * 100).toStringAsFixed(0)}%',
                              style: TextStyle(fontWeight: FontWeight.w800,
                                  color: color, fontSize: 14)),
                          if (d.name == 'Raipur')
                            GestureDetector(
                              onTap: () => context.push('/district-gis'),
                              child: const Text('Drill down →',
                                  style: TextStyle(fontSize: 10, color: AppColors.primary)),
                            ),
                        ]),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendRow(this.color, this.label);
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
    ]);
  }
}
