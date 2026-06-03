// lib/screens/district/district_gis_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/mock_data.dart' as md;
import '../../models/station.dart';
import '../../providers/auth_provider.dart';
import '../../providers/station_provider.dart';
import '../../providers/submission_provider.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/metric_card.dart';

class DistrictGisScreen extends ConsumerStatefulWidget {
  const DistrictGisScreen({super.key});
  @override
  ConsumerState<DistrictGisScreen> createState() => _DistrictGisScreenState();
}

class _DistrictGisScreenState extends ConsumerState<DistrictGisScreen> {
  RainfallStation? _selected;
  final MapController _mapCtrl = MapController();

  Color _statusColor(StationStatus s) => switch (s) {
    StationStatus.green  => AppColors.green,
    StationStatus.yellow => AppColors.yellow,
    StationStatus.red    => AppColors.red,
  };

  @override
  Widget build(BuildContext context) {
    final user     = ref.watch(authProvider);
    final stations = ref.watch(stationProvider);
    final allSubs  = ref.watch(submissionProvider);
    final reported = stations.where((s) => s.status == StationStatus.green).length;
    final missing  = stations.where((s) => s.status == StationStatus.red).length;
    final pending  = stations.where((s) => s.status == StationStatus.yellow).length;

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
        title: const Text('Raipur District GIS'),
        leading: user?.role.index == 2 || user?.role.index == 3
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => context.pop(),
              ),
        actions: [
          if (user?.role.index == 2 || user?.role.index == 3)
            IconButton(
              icon: const Icon(Icons.person_outline, color: Colors.white),
              onPressed: () => context.push('/profile'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Map
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.42,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapCtrl,
                  options: const MapOptions(
                    initialCenter: LatLng(21.22, 81.78),
                    initialZoom: 10.5,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.cgwrd.rainfall_app',
                    ),
                    MarkerLayer(
                      markers: stations.map((st) {
                        final color = _statusColor(st.status);
                        return Marker(
                          point: st.location,
                          width: 44,
                          height: 56,
                          child: GestureDetector(
                            onTap: () => setState(() => _selected = st),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: color,
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: [BoxShadow(
                                      color: color.withOpacity(0.5),
                                      blurRadius: 6, offset: const Offset(0, 2))],
                                ),
                                child: Text(st.id,
                                    style: const TextStyle(color: Colors.white,
                                        fontSize: 9, fontWeight: FontWeight.w800)),
                              ),
                              Icon(Icons.location_on, color: color, size: 22),
                            ]),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                // Legend
                Positioned(top: 12, right: 12, child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.93),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)],
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    _LegendItem(AppColors.green, 'Reported'),
                    const SizedBox(height: 5),
                    _LegendItem(AppColors.yellow, 'Pending'),
                    const SizedBox(height: 5),
                    _LegendItem(AppColors.red, 'Missing'),
                  ]),
                )),
              ],
            ),
          ),

          // Selected station popup
          if (_selected != null)
            _StationPopup(
              station: _selected!,
              onClose: () => setState(() => _selected = null),
              onDetail: () => context.push('/station/${_selected!.id}'),
            ),

          // Metrics + table
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                GridView.count(
                  crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8,
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.3,
                  children: [
                    MetricCard(label: 'Reported', value: '$reported',
                        icon: Icons.check_circle_outline, color: AppColors.green),
                    MetricCard(label: 'Missing', value: '$missing',
                        icon: Icons.cancel_outlined, color: AppColors.red),
                    MetricCard(label: 'Pending', value: '$pending',
                        icon: Icons.sync_problem, color: AppColors.yellow),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8,
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.2,
                  children: [
                    MetricCard(label: 'Avg Rainfall', value: '${avgRainfall.toStringAsFixed(1)} mm',
                        icon: Icons.water_drop_outlined, color: AppColors.accent),
                    MetricCard(label: 'Highest Station', value: highestSub != null
                        ? '${highestSub.stationId} · ${highestSub.rainfallMm.toStringAsFixed(1)}mm'
                        : '—',
                        icon: Icons.trending_up, color: AppColors.primaryDark),
                  ],
                ),
                const SizedBox(height: 14),

                // Block breakdown table
                const Text('Block-wise Summary', style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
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
                        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.07)),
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
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem(this.color, this.label);
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
    ]);
  }
}

class _StationPopup extends StatelessWidget {
  final RainfallStation station;
  final VoidCallback onClose;
  final VoidCallback onDetail;
  const _StationPopup({required this.station, required this.onClose, required this.onDetail});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        StatusBadge(status: station.status),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(station.id, style: const TextStyle(
              fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.textPrimary)),
          Text(station.name, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          if (station.lastRainfallMm != null)
            Text('${station.lastRainfallMm!.toStringAsFixed(1)} mm',
                style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
        ])),
        TextButton(onPressed: onDetail, child: const Text('Details')),
        IconButton(icon: const Icon(Icons.close, size: 18), onPressed: onClose),
      ]),
    );
  }
}
