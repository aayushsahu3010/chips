import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/station.dart';
import '../../../providers/station_provider.dart';
import '../../../widgets/status_badge.dart';

class DistrictMapTab extends ConsumerStatefulWidget {
  const DistrictMapTab({super.key});
  @override
  ConsumerState<DistrictMapTab> createState() => _DistrictMapTabState();
}

class _DistrictMapTabState extends ConsumerState<DistrictMapTab> {
  RainfallStation? _selected;
  final MapController _mapCtrl = MapController();

  Color _statusColor(StationStatus s) => switch (s) {
    StationStatus.green  => AppColors.green,
    StationStatus.yellow => AppColors.yellow,
    StationStatus.red    => AppColors.red,
  };

  @override
  Widget build(BuildContext context) {
    final stations = ref.watch(stationProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Raipur District Map'),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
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
                                color: color.withValues(alpha: 0.5),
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
              color: Colors.white.withValues(alpha: 0.93),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6)],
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

          // Selected station popup
          if (_selected != null)
            Positioned(
              bottom: 20, left: 16, right: 16,
              child: _StationPopup(
                station: _selected!,
                onClose: () => setState(() => _selected = null),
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
  const _StationPopup({required this.station, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          StatusBadge(status: station.status),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${station.id} - ${station.name}', style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.textPrimary)),
              if (station.lastSubmissionTime != null)
                Text('Last: ${DateFormat('dd MMM HH:mm').format(station.lastSubmissionTime!)}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              if (station.lastRainfallMm != null)
                Text('${station.lastRainfallMm!.toStringAsFixed(1)} mm',
                    style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
            ]
          )),
          IconButton(icon: const Icon(Icons.close, size: 20), onPressed: onClose),
        ]),
      ),
    );
  }
}
