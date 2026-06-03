import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/gps_utils.dart';
import '../../../models/submission.dart';
import '../../../models/station.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/station_provider.dart';
import '../../../providers/submission_provider.dart';
import '../../../core/constants/mock_data.dart' as md;

class OperatorSubmitTab extends ConsumerStatefulWidget {
  const OperatorSubmitTab({super.key});

  @override
  ConsumerState<OperatorSubmitTab> createState() => _OperatorSubmitTabState();
}

class _OperatorSubmitTabState extends ConsumerState<OperatorSubmitTab> {
  bool _simulateNearby = true;
  bool _gpsChecked = false;
  double _distance = 0;
  bool _showForm = false;
  final MapController _mapCtrl = MapController();

  final _formKey = GlobalKey<FormState>();
  final _rainfallCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  bool _isSubmitting = false;
  String _selectedUnit = 'mm';

  void _checkGps(LatLng stationPos) {
    final (userLat, userLon) = _simulateNearby
        ? (stationPos.latitude + 0.00005, stationPos.longitude + 0.00005)
        : (stationPos.latitude + 0.001, stationPos.longitude + 0.001);

    final dist = haversineDistance(userLat, userLon, stationPos.latitude, stationPos.longitude);
    setState(() {
      _distance = dist;
      _gpsChecked = true;
    });
  }

  void _submitData(RainfallStation station, String operatorId, double userLat, double userLon) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 800));

    double rainfallVal = double.parse(_rainfallCtrl.text);
    if (_selectedUnit == 'cm') {
      rainfallVal = rainfallVal * 10.0;
    }

    ref.read(submissionProvider.notifier).addSubmission(
      stationId: station.id,
      rainfallMm: rainfallVal,
      latitude: userLat,
      longitude: userLon,
      remarks: _remarksCtrl.text,
      operatorId: operatorId,
      simulateOffline: true,
    );
    ref.read(stationProvider.notifier).updateStatus(
      station.id,
      StationStatus.yellow, // Yellow until synced
      rainfallMm: rainfallVal,
      timestamp: DateTime.now(),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Submission saved to offline queue (Pending)'),
          backgroundColor: AppColors.yellow,
        ),
      );
      // Reset form
      _rainfallCtrl.clear();
      _remarksCtrl.clear();
      setState(() {
        _showForm = false;
        _gpsChecked = false;
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    if (user == null || user.stationId == null) return const SizedBox();

    final station = ref.watch(stationProvider).firstWhere(
          (s) => s.id == user.stationId,
          orElse: () => md.buildStations().first,
        );
    final isWithin = _distance <= kMaxAllowedDistanceMetres;

    final userLat = _simulateNearby
        ? station.location.latitude + 0.00005
        : station.location.latitude + 0.001;
    final userLon = _simulateNearby
        ? station.location.longitude + 0.00005
        : station.location.longitude + 0.001;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Submit Rainfall Data'),
        automaticallyImplyLeading: false,
      ),
      body: _showForm 
          ? _buildEntryForm(station, user.username, userLat, userLon)
          : _buildGpsCheck(station, isWithin, userLat, userLon),
    );
  }

  Widget _buildGpsCheck(RainfallStation station, bool isWithin, double userLat, double userLon) {
    return Column(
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
                CircleMarker(
                  point: station.location,
                  radius: 20,
                  useRadiusInMeter: true,
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderColor: AppColors.primary,
                  borderStrokeWidth: 2,
                ),
                if (_gpsChecked) CircleMarker(
                  point: LatLng(userLat, userLon),
                  radius: 8,
                  color: isWithin ? AppColors.green.withValues(alpha: 0.8) : AppColors.red.withValues(alpha: 0.8),
                  borderColor: Colors.white,
                  borderStrokeWidth: 2,
                ),
              ]),
              MarkerLayer(markers: [
                Marker(
                  point: station.location,
                  width: 80,
                  height: 60,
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
                if (_gpsChecked) Marker(
                  point: LatLng(userLat, userLon),
                  width: 40,
                  height: 40,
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
            child: SingleChildScrollView(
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
                      onPressed: isWithin ? () => setState(() => _showForm = true) : null,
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
        ),
      ],
    );
  }

  Widget _buildEntryForm(RainfallStation station, String operatorId, double userLat, double userLon) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _showForm = false),
          ),
          const Expanded(child: Text('Enter Rainfall', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Daily Rainfall', style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _rainfallCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    hintText: '0.0',
                    prefixIcon: const Icon(Icons.water_drop_outlined, color: AppColors.primary),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedUnit,
                          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          items: const [
                            DropdownMenuItem(value: 'mm', child: Text('mm')),
                            DropdownMenuItem(value: 'cm', child: Text('cm')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedUnit = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Please enter rainfall value';
                    if (double.tryParse(val) == null) return 'Must be a valid number';
                    if (double.parse(val) < 0) return 'Cannot be negative';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                const Text('Remarks (Optional)', style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _remarksCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Enter any observations...',
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : () => _submitData(station, operatorId, userLat, userLon),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: _isSubmitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Submit Reading', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}
