// lib/providers/submission_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/submission.dart';
import 'station_provider.dart';
import '../models/station.dart';

class SubmissionNotifier extends Notifier<List<RainfallSubmission>> {
  @override
  List<RainfallSubmission> build() {
    // Seed with some past data for demo
    final now = DateTime.now();
    return [
      RainfallSubmission(
        id: 'sub-seed-1',
        stationId: 'RP001',
        rainfallMm: 18.0,
        timestamp: now.subtract(const Duration(days: 1, hours: 2)),
        latitude: 21.2364,
        longitude: 81.7456,
        remarks: 'Clear morning, moderate rain',
        isSynced: true,
        operatorId: 'operator_rp001',
      ),
      RainfallSubmission(
        id: 'sub-seed-2',
        stationId: 'RP001',
        rainfallMm: 7.5,
        timestamp: now.subtract(const Duration(days: 2, hours: 3)),
        latitude: 21.2364,
        longitude: 81.7456,
        remarks: '',
        isSynced: true,
        operatorId: 'operator_rp001',
      ),
      RainfallSubmission(
        id: 'sub-seed-3',
        stationId: 'RP001',
        rainfallMm: 22.0,
        timestamp: now.subtract(const Duration(days: 3)),
        latitude: 21.2364,
        longitude: 81.7456,
        remarks: 'Heavy rain, gauge checked twice',
        isSynced: true,
        operatorId: 'operator_rp001',
      ),
      RainfallSubmission(
        id: 'sub-seed-4',
        stationId: 'RP002',
        rainfallMm: 14.5,
        timestamp: now.subtract(const Duration(hours: 4)),
        latitude: 21.1987,
        longitude: 81.8123,
        remarks: '',
        isSynced: true,
        operatorId: 'operator_rp002',
      ),
      RainfallSubmission(
        id: 'sub-seed-5',
        stationId: 'RP005',
        rainfallMm: 9.0,
        timestamp: now.subtract(const Duration(hours: 5)),
        latitude: 21.2987,
        longitude: 81.6543,
        remarks: '',
        isSynced: false, // pending sync
        operatorId: 'operator_rp005',
      ),
    ];
  }

  void addSubmission({
    required String stationId,
    required double rainfallMm,
    required double latitude,
    required double longitude,
    required String operatorId,
    String remarks = '',
    bool simulateOffline = false,
  }) {
    final sub = RainfallSubmission(
      id: const Uuid().v4(),
      stationId: stationId,
      rainfallMm: rainfallMm,
      timestamp: DateTime.now(),
      latitude: latitude,
      longitude: longitude,
      remarks: remarks,
      isSynced: !simulateOffline,
      operatorId: operatorId,
    );
    state = [...state, sub];

    // Update station status
    ref.read(stationProvider.notifier).updateStatus(
          stationId,
          simulateOffline ? StationStatus.yellow : StationStatus.green,
          rainfallMm: rainfallMm,
          timestamp: sub.timestamp,
        );
  }

  void syncAll() {
    // First grab pending before marking synced
    final wasPending = state.where((s) => !s.isSynced).toList();
    state = state.map((s) => s.copyWith(isSynced: true)).toList();
    for (final sub in wasPending) {
      ref.read(stationProvider.notifier).updateStatus(
            sub.stationId,
            StationStatus.green,
            rainfallMm: sub.rainfallMm,
            timestamp: sub.timestamp,
          );
    }
  }

  List<RainfallSubmission> forStation(String stationId) =>
      state.where((s) => s.stationId == stationId).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

  List<RainfallSubmission> get pendingSync =>
      state.where((s) => !s.isSynced).toList();

  bool hasSubmittedToday(String stationId) {
    final today = DateTime.now();
    return state.any((s) =>
        s.stationId == stationId &&
        s.timestamp.year == today.year &&
        s.timestamp.month == today.month &&
        s.timestamp.day == today.day);
  }
}

final submissionProvider =
    NotifierProvider<SubmissionNotifier, List<RainfallSubmission>>(
        () => SubmissionNotifier());

// Offline simulation toggle
class OfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
}

final offlineModeProvider =
    NotifierProvider<OfflineNotifier, bool>(() => OfflineNotifier());
