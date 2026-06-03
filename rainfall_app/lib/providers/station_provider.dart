// lib/providers/station_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/station.dart';
import '../core/constants/mock_data.dart';

class StationNotifier extends Notifier<List<RainfallStation>> {
  @override
  List<RainfallStation> build() => buildStations();

  void updateStatus(String stationId, StationStatus status,
      {double? rainfallMm, DateTime? timestamp}) {
    state = state.map((s) {
      if (s.id == stationId) {
        s.status = status;
        if (rainfallMm != null) s.lastRainfallMm = rainfallMm;
        if (timestamp != null) s.lastSubmissionTime = timestamp;
      }
      return s;
    }).toList();
  }

  RainfallStation? byId(String id) {
    try {
      return state.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  List<RainfallStation> forBlock(String blockId) =>
      state.where((s) => s.blockId == blockId).toList();

  List<RainfallStation> forDistrict(String districtId) =>
      state.where((s) => s.districtId == districtId).toList();
}

final stationProvider =
    NotifierProvider<StationNotifier, List<RainfallStation>>(
        () => StationNotifier());

// Simulated GPS location provider (for demo toggle)
class SimulatedGpsNotifier extends Notifier<bool> {
  @override
  bool build() => true; // default: within 20m

  void toggle() => state = !state;
}

final simulatedWithinRangeProvider =
    NotifierProvider<SimulatedGpsNotifier, bool>(() => SimulatedGpsNotifier());
