// lib/models/station.dart
import 'package:latlong2/latlong.dart';

enum StationStatus { green, yellow, red }

class RainfallStation {
  final String id;
  final String name;
  final String villageId;
  final String blockId;
  final String districtId;
  final LatLng location;
  StationStatus status;
  double? lastRainfallMm;
  DateTime? lastSubmissionTime;

  RainfallStation({
    required this.id,
    required this.name,
    required this.villageId,
    required this.blockId,
    required this.districtId,
    required this.location,
    this.status = StationStatus.red,
    this.lastRainfallMm,
    this.lastSubmissionTime,
  });
}
