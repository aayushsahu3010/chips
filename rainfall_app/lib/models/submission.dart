// lib/models/submission.dart
// No Hive codegen — using simple in-memory state + Riverpod for MVP

class RainfallSubmission {
  final String id;
  final String stationId;
  final double rainfallMm;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final String remarks;
  final bool isSynced;
  final String operatorId;

  const RainfallSubmission({
    required this.id,
    required this.stationId,
    required this.rainfallMm,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    this.remarks = '',
    this.isSynced = false,
    required this.operatorId,
  });

  RainfallSubmission copyWith({bool? isSynced}) => RainfallSubmission(
        id: id,
        stationId: stationId,
        rainfallMm: rainfallMm,
        timestamp: timestamp,
        latitude: latitude,
        longitude: longitude,
        remarks: remarks,
        isSynced: isSynced ?? this.isSynced,
        operatorId: operatorId,
      );
}
