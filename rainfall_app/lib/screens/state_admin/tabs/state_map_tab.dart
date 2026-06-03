import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/station.dart';
import '../../../providers/station_provider.dart';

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

class StateMapTab extends ConsumerWidget {
  const StateMapTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationProvider);

    final reported = stations.where((s) => s.status == StationStatus.green).length;
    final missing  = stations.where((s) => s.status == StationStatus.red).length;
    final pending  = stations.where((s) => s.status == StationStatus.yellow).length;
    final total    = stations.length;

    // Mock district summaries for state view (Raipur + 2 simulated)
    final districtSummaries = [
      _DistrictSummary(
        name: 'Raipur', center: const LatLng(21.25, 81.63),
        total: total, reported: reported, missing: missing, pending: pending,
      ),
      _DistrictSummary(
        name: 'Bilaspur', center: const LatLng(22.09, 82.13),
        total: 8, reported: 0, missing: 8, pending: 0, // Mock Red
      ),
      _DistrictSummary(
        name: 'Durg', center: const LatLng(21.19, 81.28),
        total: 6, reported: 3, missing: 2, pending: 1, // Mock Yellow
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
        title: const Text('Chhattisgarh Map'),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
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
                        if (d.name == 'Raipur') {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('In production, this drills down to District Map.')));
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${d.name} mock data.')));
                        }
                      },
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(
                                color: color.withValues(alpha: 0.5),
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
              color: Colors.white.withValues(alpha: 0.93),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6)],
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
