// lib/screens/operator/map_gps_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/gps_utils.dart';
import '../../providers/station_provider.dart';

class MapGpsScreen extends ConsumerStatefulWidget {
  final String stationId;
  const MapGpsScreen({super.key, required this.stationId});

  @override
  ConsumerState<MapGpsScreen> createState() => _MapGpsScreenState();
}

class _MapGpsScreenState extends ConsumerState<MapGpsScreen> {
  bool _simulateNearby = true;
  bool _gpsChecked = false;
  double _distance = 0;
  final MapController _mapCtrl = MapController();

  void _checkGps(LatLng stationPos) {
    // Simulate GPS: if nearby, use station coords; otherwise offset by 50m
    final (userLat, userLon) = _simulateNearby
        ? (stationPos.latitude + 0.00005, stationPos.longitude + 0.00005)
        : (stationPos.latitude + 0.001, stationPos.longitude + 0.001);

    final dist = haversineDistance(userLat, userLon, stationPos.latitude, stationPos.longitude);
    setState(() {
      _distance = dist;
      _gpsChecked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stations = ref.watch(stationProvider);
    final station = stations.firstWhere((s) => s.id == widget.stationId);
    final isWithin = _distance <= kMaxAllowedDistanceMetres;

    // Simulated user position
    final userLat = _simulateNearby
        ? station.location.latitude + 0.00005
        : station.location.latitude + 0.001;
    final userLon = _simulateNearby
        ? station.location.longitude + 0.00005
        : station.location.longitude + 0.001;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('GPS Check · ${station.id}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Map
          Expanded(
            flex: 6,
            child: FlutterMap(
              mapController: _mapCtrl,
              options: MapOptions(
                initialCenter: station.location,
                initialZoom: 16,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.cgwrd.rainfall_app',
                ),
                CircleLayer(circles: [
                  // 20m allowed radius around station
                  CircleMarker(
                    point: station.location,
                    radius: 20,
                    useRadiusInMeter: true,
                    color: AppColors.primary.withOpacity(0.15),
                    borderColor: AppColors.primary,
                    borderStrokeWidth: 2,
                  ),
                  // User location
                  if (_gpsChecked) CircleMarker(
                    point: LatLng(userLat, userLon),
                    radius: 8,
                    color: isWithin
                        ? AppColors.green.withOpacity(0.8)
                        : AppColors.red.withOpacity(0.8),
                    borderColor: Colors.white,
                    borderStrokeWidth: 2,
                  ),
                ]),
                MarkerLayer(markers: [
                  // Station marker
                  Marker(
                    point: station.location,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(station.id, style: const TextStyle(
                            color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                      const Icon(Icons.location_on, color: AppColors.primary, size: 28),
                    ]),
                  ),
                  // User marker
                  if (_gpsChecked) Marker(
                    point: LatLng(userLat, userLon),
                    child: Icon(
                      Icons.my_location,
                      color: isWithin ? AppColors.green : AppColors.red,
                      size: 30,
                    ),
                  ),
                ]),
              ],
            ),
          ),

          // Bottom Panel
          Expanded(
            flex: 4,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(station.name, style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('Allowed radius: ${kMaxAllowedDistanceMetres.toInt()} metres from station',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),

                  // Demo toggle
                  Row(children: [
                    const Icon(Icons.science_outlined, size: 14, color: AppColors.yellow),
                    const SizedBox(width: 6),
                    const Text('Simulate Near Station', style: TextStyle(fontSize: 13)),
                    const Spacer(),
                    Switch(
                      value: _simulateNearby,
                      onChanged: (v) => setState(() {
                        _simulateNearby = v;
                        if (_gpsChecked) _checkGps(station.location);
                      }),
                      activeColor: AppColors.green,
                    ),
                  ]),
                  const SizedBox(height: 12),

                  if (_gpsChecked) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isWithin ? AppColors.greenBg : AppColors.redBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: isWithin ? AppColors.green : AppColors.red,
                            width: 1.5),
                      ),
                      child: Row(children: [
                        Icon(isWithin ? Icons.check_circle : Icons.cancel,
                            color: isWithin ? AppColors.green : AppColors.red),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            isWithin ? 'Within allowed range ✓' : 'Too far from station ✗',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isWithin ? AppColors.green : AppColors.red,
                            ),
                          ),
                          Text(
                            'Distance: ${_distance.toStringAsFixed(1)} m'
                            ' (max ${kMaxAllowedDistanceMetres.toInt()} m)',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ])),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.upload_outlined),
                        label: const Text('Proceed to Submit Data'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isWithin ? AppColors.primary : Colors.grey,
                        ),
                        onPressed: isWithin
                            ? () => context.push('/rainfall-entry/${station.id}')
                            : null,
                      ),
                    ),
                  ] else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.my_location),
                        label: const Text('Check My GPS Location'),
                        onPressed: () => _checkGps(station.location),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
